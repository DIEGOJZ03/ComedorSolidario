(() => {
    const selector = document.getElementById('modalidad');
    if (selector) {
        function mostrar() {
            document.querySelectorAll('[data-modalidad]').forEach(panel => {
                const activo = panel.dataset.modalidad === selector.value;
                panel.hidden = !activo;
                panel.querySelectorAll('input,select').forEach(input => {
                    input.disabled = !activo;
                    input.required = activo;
                });
            });
            document.querySelectorAll('[data-modalidad-btn]').forEach(btn => {
                btn.classList.toggle('is-active', btn.dataset.modalidadBtn === selector.value);
            });
        }
        document.querySelectorAll('[data-modalidad-btn]').forEach(btn => {
            btn.addEventListener('click', () => {
                selector.value = btn.dataset.modalidadBtn;
                selector.dispatchEvent(new Event('change'));
            });
        });
        selector.addEventListener('change', mostrar);
        mostrar();
    }

    const plantillaCatalogo = document.getElementById('catalogoProductosDonacion');
    const catalogo = plantillaCatalogo
        ? Array.from(plantillaCatalogo.content.querySelectorAll('option')).map(o => ({
            nombre: o.value, id: o.dataset.id, unidad: o.dataset.unidad, cat: o.dataset.cat
        }))
        : [];

    /** Un producto pertenece a la categoría elegida; "Otro producto" está disponible en todas. */
    function perteneceACategoria(cat, productoCat) {
        if (productoCat === 'TODOS') return cat !== 'DINERO';
        return cat === productoCat;
    }

    function configurarBloqueChips(bloque) {
        const selectTipo = bloque.querySelector('[data-tipo-cantidad]');
        const inputProd = bloque.querySelector('[data-producto-input]');
        const tipoBtns = bloque.querySelectorAll('[data-tipo-btn]');
        const prodChips = bloque.querySelectorAll('[data-prod-chip]');
        const datalist = bloque.querySelector('datalist');
        const avisoVacio = bloque.querySelector('[data-sin-productos-categoria]');

        /** Rellena el autocompletado solo con productos de la categoría actual. */
        function llenarDatalist(cat) {
            if (!datalist || !plantillaCatalogo) return;
            datalist.replaceChildren(...catalogo
                .filter(p => perteneceACategoria(cat, p.cat))
                .map(p => {
                    const opt = document.createElement('option');
                    opt.value = p.nombre;
                    opt.dataset.id = p.id;
                    opt.dataset.unidad = p.unidad;
                    return opt;
                }));
        }

        /** Si el producto escrito es de otra categoría, se limpia para no enviar un dato incoherente. */
        function limpiarSiNoCorresponde(cat) {
            if (!inputProd || cat === 'OTROS' || cat === 'DINERO') return; // main.js gestiona estos casos.
            const texto = inputProd.value.trim().toLowerCase();
            if (!texto) return;
            const producto = catalogo.find(p => p.nombre.toLowerCase() === texto);
            const esOpcionOtro = texto.includes('otro');
            if (esOpcionOtro || (producto && !perteneceACategoria(cat, producto.cat))) inputProd.value = '';
        }

        function sincronizarUI() {
            const cat = selectTipo ? selectTipo.value : 'ALIMENTOS';
            tipoBtns.forEach(b => b.classList.toggle('is-active', b.dataset.tipoBtn === cat));
            let visiblesCatalogo = 0;
            prodChips.forEach(c => {
                const cCat = c.dataset.cat;
                const visible = cat === 'OTROS' ? cCat === 'TODOS' : perteneceACategoria(cat, cCat);
                c.hidden = !visible;
                if (visible && cCat !== 'TODOS') visiblesCatalogo++;
                c.classList.toggle('is-active', inputProd && inputProd.value.trim().toLowerCase() === c.dataset.nombre.toLowerCase());
            });
            if (avisoVacio) avisoVacio.hidden = !(visiblesCatalogo === 0 && (cat === 'ALIMENTOS' || cat === 'UTENSILIOS'));
        }

        tipoBtns.forEach(btn => {
            btn.addEventListener('click', () => {
                if (!selectTipo) return;
                const cat = btn.dataset.tipoBtn;
                selectTipo.value = cat;
                limpiarSiNoCorresponde(cat);
                llenarDatalist(cat);
                // main.js escucha este cambio y recalcula unidad, ID del producto y sección Otros.
                selectTipo.dispatchEvent(new Event('change'));
                sincronizarUI();
            });
        });
        llenarDatalist(selectTipo ? selectTipo.value : 'ALIMENTOS');

        prodChips.forEach(chip => {
            chip.addEventListener('click', () => {
                if (!inputProd) return;
                inputProd.value = chip.dataset.nombre;
                inputProd.dispatchEvent(new Event('input'));
                inputProd.dispatchEvent(new Event('change'));
                sincronizarUI();
                const cant = bloque.querySelector('[data-input-cantidad]');
                if (cant && chip.dataset.cat !== 'TODOS') cant.focus();
            });
        });

        if (inputProd) inputProd.addEventListener('input', sincronizarUI);
        if (selectTipo) selectTipo.addEventListener('change', sincronizarUI);
        sincronizarUI();
    }

    const contenedor = document.getElementById('contenedor-donaciones');
    if (contenedor) {
        contenedor.querySelectorAll('[data-donacion-item]').forEach(configurarBloqueChips);
    }
    const btnAgregar = document.getElementById('btnAgregarDonacion');
    const btnSubmit = document.getElementById('btnSubmitDonacion');
    if (!contenedor || !btnAgregar) return;

    const MAX_DONACIONES = Math.min(5, Math.max(1, Number(contenedor.dataset.limite) || 1));

    function actualizarNumeracion() {
        const items = contenedor.querySelectorAll('[data-donacion-item]');
        const multiple = items.length > 1;
        items.forEach((item, idx) => {
            const num = idx + 1;
            const header = item.querySelector('.donacion-bloque-header');
            const titulo = item.querySelector('[data-donacion-titulo]');
            const btnQuitar = item.querySelector('[data-quitar-donacion]');
            if (header) header.hidden = !multiple;
            if (titulo) titulo.textContent = 'Donación #' + num;
            if (btnQuitar) btnQuitar.hidden = idx === 0;
            item.classList.toggle('donacion-bloque--multiple', multiple);
        });
        btnAgregar.disabled = items.length >= MAX_DONACIONES;
        if (btnSubmit) {
            btnSubmit.textContent = multiple
                ? 'Registrar ' + items.length + ' donaciones'
                : 'Registrar donación';
        }
    }

    btnAgregar.addEventListener('click', () => {
        const items = contenedor.querySelectorAll('[data-donacion-item]');
        if (items.length >= MAX_DONACIONES) return;
        const base = items[0];
        const clon = base.cloneNode(true);
        const sufijo = '-' + Date.now() + '-' + (items.length + 1);

        clon.querySelectorAll('[id]').forEach(el => {
            const oldId = el.id;
            const newId = oldId + sufijo;
            el.id = newId;
            const label = clon.querySelector('label[for="' + oldId + '"]');
            if (label) label.setAttribute('for', newId);
        });

        const selectTipo = clon.querySelector('[data-tipo-cantidad]');
        const inputProducto = clon.querySelector('[data-producto-input]');
        const hiddenProducto = clon.querySelector('[data-producto-id-hidden]');
        const datalist = clon.querySelector('datalist');
        const inputOtro = clon.querySelector('[data-input-otro-producto]');
        const selectUnidad = clon.querySelector('[data-unidad-cantidad]');
        const inputCantidad = clon.querySelector('[data-input-cantidad]');
        const inputDescripcion = clon.querySelector('textarea[name="descripcion"]');

        if (datalist && inputProducto) {
            const nuevoIdList = 'listaProductosCatalogo' + sufijo;
            datalist.id = nuevoIdList;
            inputProducto.setAttribute('list', nuevoIdList);
        }

        if (selectTipo) selectTipo.value = 'ALIMENTOS';
        if (inputProducto) inputProducto.value = '';
        if (hiddenProducto) hiddenProducto.value = '';
        if (inputOtro) {
            inputOtro.value = '';
            inputOtro.setCustomValidity('');
        }
        if (selectUnidad) selectUnidad.value = 'kg';
        if (inputCantidad) {
            inputCantidad.value = '';
            inputCantidad.setCustomValidity('');
        }
        if (inputDescripcion) inputDescripcion.value = '';

        const btnQuitar = clon.querySelector('[data-quitar-donacion]');
        if (btnQuitar) {
            btnQuitar.addEventListener('click', () => {
                clon.remove();
                actualizarNumeracion();
            });
        }

        contenedor.appendChild(clon);
        if (window.configurarValidacionBloqueCantidad) {
            window.configurarValidacionBloqueCantidad(clon);
        }
        configurarBloqueChips(clon);
        actualizarNumeracion();
    });

    actualizarNumeracion();
})();
