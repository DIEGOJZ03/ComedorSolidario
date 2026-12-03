// Controles compartidos para los listados de todos los roles.
document.addEventListener('DOMContentLoaded', () => {
    const alfabeto = new Intl.Collator('es', { sensitivity: 'base', numeric: true });
    const normalizar = texto => texto.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim();
    const textoCelda = celda => {
        if (!celda) return '';
        if (celda.dataset.sortValue !== undefined) return celda.dataset.sortValue.trim();
        const copia = celda.cloneNode(true);
        copia.querySelectorAll('.visually-hidden,script,style').forEach(nodo => nodo.remove());
        return copia.textContent.replace(/\s+/g, ' ').trim();
    };
    const numero = texto => {
        const coincidencia = texto.match(/[+-]?\d+(?:[.,\s\u00a0\u202f]\d+)*/);
        if (!coincidencia) return null;
        let valor = coincidencia[0].replace(/\s/g, '');
        const coma = valor.lastIndexOf(','), punto = valor.lastIndexOf('.');
        if (coma >= 0 && punto >= 0) {
            valor = coma > punto ? valor.replace(/\./g, '').replace(',', '.') : valor.replace(/,/g, '');
        } else if (coma >= 0) {
            valor = /^[-+]?\d{1,3}(,\d{3})+$/.test(valor) ? valor.replace(/,/g, '') : valor.replace(',', '.');
        } else if ((valor.match(/\./g) || []).length > 1) {
            valor = valor.replace(/\./g, '');
        }
        const resultado = Number(valor);
        return Number.isFinite(resultado) ? resultado : null;
    };
    const fecha = texto => {
        const iso = texto.match(/\b(\d{4})-(\d{2})-(\d{2})(?:[T\s]+(\d{2}):(\d{2})(?::(\d{2}))?)?/);
        if (iso) return Date.UTC(+iso[1], +iso[2] - 1, +iso[3], +(iso[4] || 0), +(iso[5] || 0), +(iso[6] || 0));
        const local = texto.match(/\b(\d{2})\/(\d{2})\/(\d{4})/);
        return local ? Date.UTC(+local[3], +local[2] - 1, +local[1]) : null;
    };
    const tipoColumna = (nombre, cabecera) => {
        if (cabecera.dataset.sortType) return cabecera.dataset.sortType;
        if (/prioridad/.test(nombre)) return 'prioridad';
        if (/fecha|registro|^entrega$/.test(nombre)) return 'fecha';
        if (/^id\b|cantidad|^ruta$|^donacion$|^aporte$|^solicitud de origen$/.test(nombre)) return 'numero';
        return 'texto';
    };
    const etiquetasOrden = (tipo, descendente) => {
        if (tipo === 'numero') return descendente ? '9 → 1' : '1 → 9';
        if (tipo === 'fecha') return descendente ? 'Más recientes primero' : 'Más antiguas primero';
        if (tipo === 'prioridad') return descendente ? 'Alta → Baja' : 'Baja → Alta';
        return descendente ? 'Z → A' : 'A → Z';
    };

    document.querySelectorAll('main table').forEach((tabla, indice) => {
        if (tabla.dataset.ordenPreparado || tabla.dataset.orderDisabled === 'true' || !tabla.tHead || !tabla.tBodies.length) return;
        const permitidas = (tabla.dataset.orderColumns || '').split('|').map(normalizar).filter(Boolean);
        const excluidas = (tabla.dataset.orderExclude || '').split('|').map(normalizar).filter(Boolean);
        const cabeceras = Array.from(tabla.tHead.rows[tabla.tHead.rows.length - 1].cells);
        const columnas = cabeceras.map((cabecera, posicion) => {
            const nombre = cabecera.textContent.replace(/\s+/g, ' ').trim();
            return { cabecera, posicion, nombre, tipo: tipoColumna(normalizar(nombre), cabecera) };
        }).filter(columna => {
            const nombre = normalizar(columna.nombre);
            const identificador = /^id\b|^(ruta|donacion|aporte|solicitud de origen)$/.test(nombre);
            return nombre && (!identificador || permitidas.includes(nombre)) && !/^acciones?$|^opciones?$|^operaciones?$/.test(nombre)
                && !excluidas.includes(nombre) && (!permitidas.length || permitidas.includes(nombre));
        });
        if (!columnas.length) return;
        tabla.dataset.ordenPreparado = 'true';
        if (!tabla.id) tabla.id = `listado-ordenable-${indice}`;
        const cuerpo = tabla.tBodies[0];
        const filas = Array.from(cuerpo.rows).filter(fila => fila.cells.length === cabeceras.length && Array.from(fila.cells).every(celda => celda.colSpan === 1))
            .map((fila, original) => ({ fila, original, ocultaInicialmente: fila.hidden, valores: Array.from(fila.cells, textoCelda) }));
        const titulo = tabla.caption?.textContent.trim() || tabla.closest('.panel,section')?.querySelector('h2,h3')?.textContent.trim()
            || document.querySelector('main h1')?.textContent.trim() || 'este listado';
        const barra = document.createElement('div');
        barra.className = 'table-order-toolbar';
        barra.setAttribute('role', 'group');
        barra.setAttribute('aria-label', `Orden y filtros de ${titulo}`);
        const campo = (tituloCampo, sufijo) => {
            const grupo = document.createElement('div');
            grupo.className = 'table-order-field';
            const etiqueta = document.createElement('label');
            const selector = document.createElement('select');
            selector.id = `${tabla.id}-${sufijo}`;
            selector.className = 'form-select form-select-sm';
            selector.setAttribute('aria-controls', tabla.id);
            etiqueta.htmlFor = selector.id;
            etiqueta.textContent = tituloCampo;
            grupo.append(etiqueta, selector);
            barra.append(grupo);
            return selector;
        };
        const orden = campo('Ordenar por', 'orden');
        const permiteOrdenOriginal = tabla.dataset.orderOriginal !== 'false';
        if (permiteOrdenOriginal) orden.add(new Option('Orden original', ''));
        columnas.forEach(columna => {
            const simbolo = columna.tipo === 'numero' ? '123' : columna.tipo === 'fecha' ? 'Fecha' : columna.tipo === 'prioridad' ? 'Prioridad' : 'A–Z';
            orden.add(new Option(`${simbolo} · ${columna.nombre}`, String(columna.posicion)));
        });
        const ordenInicial = permiteOrdenOriginal ? '' : String(columnas[0].posicion);
        orden.value = ordenInicial;
        orden.disabled = !filas.length;
        const direccion = document.createElement('button');
        direccion.type = 'button';
        direccion.className = 'btn btn-outline-primary btn-sm';
        direccion.setAttribute('aria-controls', tabla.id);
        direccion.disabled = true;
        direccion.textContent = '↑ Ascendente';
        barra.append(direccion);

        const filtros = [];
        columnas.filter(columna => /^(comedor|comedor destinatario|necesidad|producto)$/.test(normalizar(columna.nombre))).forEach(columna => {
            const valores = Array.from(new Set(filas.map(fila => fila.valores[columna.posicion]).filter(Boolean))).sort(alfabeto.compare);
            if (valores.length < 2) return;
            const filtro = campo(columna.nombre, `filtro-${columna.posicion}`);
            filtro.add(new Option('Todos', ''));
            valores.forEach(valor => filtro.add(new Option(valor, valor)));
            filtros.push({ selector: filtro, posicion: columna.posicion });
        });
        const restablecer = document.createElement('button');
        restablecer.type = 'button';
        restablecer.className = 'btn btn-outline-secondary btn-sm';
        restablecer.textContent = 'Restablecer';
        restablecer.setAttribute('aria-controls', tabla.id);
        const estado = document.createElement('span');
        estado.className = 'table-order-status';
        estado.setAttribute('role', 'status');
        estado.setAttribute('aria-live', 'polite');
        estado.setAttribute('aria-atomic', 'true');
        barra.append(restablecer, estado);
        tabla.before(barra);
        let descendente = false;
        let filaVacia = null;
        const clave = (fila, columna) => {
            const valor = fila.valores[columna.posicion];
            if (columna.tipo === 'numero') return numero(valor);
            if (columna.tipo === 'fecha') return fecha(valor);
            if (columna.tipo === 'prioridad') {
                const prioridad = valor.match(/\b(BAJA|MEDIA|ALTA)\b/i);
                return prioridad ? { BAJA: 0, MEDIA: 1, ALTA: 2 }[prioridad[1].toUpperCase()] : null;
            }
            return valor || null;
        };
        const actualizar = () => {
            const columna = columnas.find(columna => String(columna.posicion) === orden.value);
            const ordenadas = [...filas];
            if (columna) ordenadas.sort((a, b) => {
                const izquierda = clave(a, columna), derecha = clave(b, columna);
                // Fechas o valores ausentes quedan al final en ambas direcciones.
                if (izquierda === null || derecha === null) return izquierda === derecha ? a.original - b.original : izquierda === null ? 1 : -1;
                const resultado = typeof izquierda === 'number' ? izquierda - derecha : alfabeto.compare(izquierda, derecha);
                return (descendente ? -resultado : resultado) || a.original - b.original;
            });
            let visibles = 0;
            const fragmento = document.createDocumentFragment();
            ordenadas.forEach(registro => {
                registro.fila.hidden = registro.ocultaInicialmente || filtros.some(filtro => filtro.selector.value && registro.valores[filtro.posicion] !== filtro.selector.value);
                if (!registro.fila.hidden) visibles++;
                fragmento.append(registro.fila);
            });
            cuerpo.append(fragmento);
            if (filaVacia) { filaVacia.remove(); filaVacia = null; }
            if (filas.length && !visibles) {
                filaVacia = document.createElement('tr');
                const celda = document.createElement('td');
                celda.colSpan = cabeceras.length;
                celda.className = 'text-secondary py-4';
                celda.textContent = 'No hay registros que coincidan con los filtros seleccionados.';
                filaVacia.append(celda);
                cuerpo.append(filaVacia);
            }
            columnas.forEach(actual => actual.cabecera.removeAttribute('aria-sort'));
            if (columna) columna.cabecera.setAttribute('aria-sort', descendente ? 'descending' : 'ascending');
            direccion.disabled = !columna || !filas.length;
            direccion.textContent = columna ? `${descendente ? '↓' : '↑'} ${etiquetasOrden(columna.tipo, descendente)}` : '↑ Ascendente';
            direccion.title = 'Pulsa para invertir el orden';
            estado.textContent = `${visibles} de ${filas.length} registros${columna ? ` · ${columna.nombre}: ${etiquetasOrden(columna.tipo, descendente)}` : ''}`;
            if (tabla.tFoot && filtros.some(filtro => filtro.selector.value)) estado.textContent += '. Los totales del pie corresponden al listado completo.';
        };
        orden.addEventListener('change', () => { descendente = false; actualizar(); });
        direccion.addEventListener('click', () => { descendente = !descendente; actualizar(); });
        filtros.forEach(filtro => filtro.selector.addEventListener('change', actualizar));
        restablecer.addEventListener('click', () => {
            orden.value = ordenInicial;descendente = false;
            filtros.forEach(filtro => { filtro.selector.value = ''; });
            actualizar();
        });
        actualizar();
    });
});
