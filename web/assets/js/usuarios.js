// Campos que dependen del rol o de un cambio real de estado en una cuenta existente.
(() => {
    const form = document.querySelector('[data-usuario-form]');
    if (!form) return;
    const rol = form.querySelector('[name="rol"]');
    const grupoComedor = form.querySelector('[data-comedor-asignado]');
    const comedor = form.querySelector('[name="comedorId"]');
    const estado = form.querySelector('[name="estado"]');
    const grupoMotivo = form.querySelector('[data-motivo-estado]');
    const motivo = form.querySelector('[name="motivo"]');

    const actualizarRol = () => {
        const esComedor = rol.value === 'COMEDOR' || rol.value === 'DONADOR_ENCARGADO';
        grupoComedor.hidden = !esComedor;
        comedor.disabled = !esComedor;
        comedor.required = esComedor;
        if (!esComedor) comedor.value = '';
    };
    const actualizarEstado = () => {
        const cambia = form.dataset.cuentaExistente === 'true'
            && estado.value !== form.dataset.estadoOriginal;
        grupoMotivo.hidden = !cambia;
        motivo.disabled = !cambia;
        motivo.required = cambia;
    };
    rol.addEventListener('change', actualizarRol);
    estado.addEventListener('change', actualizarEstado);
    actualizarRol();
    actualizarEstado();
})();
