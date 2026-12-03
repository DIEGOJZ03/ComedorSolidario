<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="ui" tagdir="/WEB-INF/tags" %>
<c:set var="titulo" value="Formulario de comedor"/>
<%@ include file="/views/common/header.jspf" %>
<div class="page-heading">
    <p class="eyebrow">Administración</p>
    <h1>${comedor.id == 0 ? "Registrar comedor" : "Editar comedor"}</h1>
    <p class="text-secondary">Completa la información que verán los donadores.</p>
</div>
<form method="post" action="${ctx}/admin/comedores" enctype="multipart/form-data" class="panel row g-3">
    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
    <input type="hidden" name="accion" value="guardar">
    <input type="hidden" name="id" value="${comedor.id}">
    <div class="col-md-6">
        <label class="form-label" for="nombre">Nombre del comedor</label>
        <input class="form-control" id="nombre" name="nombre" type="text" maxlength="120" required value='<c:out value="${pageContext.request.method eq 'POST' ? param.nombre : comedor.nombre}"/>'>
    </div>
    <div class="col-md-6">
        <label class="form-label" for="direccion">Dirección</label>
        <input class="form-control" id="direccion" name="direccion" type="text" maxlength="200" required value='<c:out value="${pageContext.request.method eq 'POST' ? param.direccion : comedor.direccion}"/>'>
    </div>
    <div class="col-md-6">
        <label class="form-label" for="provincia">Provincia</label>
        <select class="form-select" id="provincia" name="provincia" required data-provincia-comedor>
            <option value="">Selecciona una provincia</option>
            <c:forEach var="ubicacion" items="${ubicaciones}">
                <option value="${ubicacion.key}" ${provinciaSeleccionada == ubicacion.key ? 'selected' : ''}><c:out value="${ubicacion.key}"/></option>
            </c:forEach>
        </select>
    </div>
    <div class="col-md-6">
        <label class="form-label" for="distrito">Distrito</label>
        <select class="form-select" id="distrito" name="distrito" required data-distrito-comedor aria-describedby="distrito-ayuda">
            <option value="">Selecciona un distrito</option>
            <c:forEach var="ubicacion" items="${ubicaciones}">
                <optgroup label="${ubicacion.key}" data-provincia="${ubicacion.key}">
                    <c:forEach var="d" items="${ubicacion.value}">
                        <option value="<c:out value='${d}'/>" ${provinciaSeleccionada == ubicacion.key and distritoSeleccionado == d ? 'selected' : ''}><c:out value="${d}"/></option>
                    </c:forEach>
                </optgroup>
            </c:forEach>
        </select>
        <p class="form-text" id="distrito-ayuda">Elige primero la provincia y después su distrito.</p>
    </div>
    <c:if test="${not empty avisoUbicacion}"><div class="col-12"><p class="text-danger mb-0" role="alert"><c:out value="${avisoUbicacion}"/></p></div></c:if>
    <div class="col-md-6">
        <label class="form-label" for="zona">Zona</label>
        <input class="form-control" id="zona" name="zona" type="text" maxlength="80" required value='<c:out value="${pageContext.request.method eq 'POST' ? param.zona : comedor.zona}"/>'>
    </div>
    <div class="col-md-6">
        <c:set var="responsableSeleccionado" value="${pageContext.request.method eq 'POST' ? param.responsableId : comedor.responsableId}"/>
        <label class="form-label" for="responsableId">Responsable del comedor</label>
        <select class="form-select" id="responsableId" name="responsableId" ${comedor.id == 0 ? 'required' : ''} data-responsable-comedor aria-describedby="responsable-ayuda responsable-correo">
            <option value="">${comedor.id == 0 ? 'Selecciona una persona registrada' : 'Sin acceso de responsable (conservar contacto histórico)'}</option>
            <c:forEach var="persona" items="${responsables}">
                <c:set var="noDisponible" value="${(persona.rol == 'COMEDOR' && persona.comedorId != comedor.id) || (not empty persona.comedorResponsableId && persona.comedorResponsableId != comedor.id)}"/>
                <option value="${persona.id}" data-email="<c:out value='${persona.email}'/>" ${responsableSeleccionado == persona.id ? 'selected' : ''} ${noDisponible ? 'disabled' : ''}><c:out value="${persona.nombre} ${persona.apellido}"/> · <c:out value="${persona.email}"/>${persona.estado != 'ACTIVO' ? ' (cuenta inactiva)' : ''}${noDisponible ? ' (asignado a otro comedor)' : ''}</option>
            </c:forEach>
        </select>
        <p class="form-text mb-1" id="responsable-correo" data-responsable-correo aria-live="polite"><c:forEach var="persona" items="${responsables}"><c:if test="${responsableSeleccionado == persona.id}">Correo de acceso: <c:out value="${persona.email}"/>.</c:if></c:forEach></p>
        <p class="form-text" id="responsable-ayuda">La persona usa su correo y contraseña actuales. Si es donador, conserva sus aportes y obtiene «Gestionar mi comedor». Los administradores no pueden asignarse. Las nuevas cuentas aparecen al volver a abrir este formulario.</p>
        <c:if test="${comedor.id != 0 && empty comedor.responsableId && not empty comedor.responsable}"><p class="form-text">Contacto histórico: <c:out value="${comedor.responsable}"/>. Selecciona su cuenta para habilitarle el acceso.</p></c:if>
    </div>
    <div class="col-md-6">
        <label class="form-label" for="telefono">Teléfono celular (9 dígitos)</label>
        <input class="form-control" id="telefono" name="telefono" type="tel" pattern="9[0-9]{8}" minlength="9" maxlength="9" inputmode="numeric" placeholder="987654321" title="Escribe un número celular válido de 9 dígitos que empiece con 9 (ej. 987654321)" required value='<c:out value="${pageContext.request.method eq 'POST' ? param.telefono : comedor.telefono}"/>'>
    </div>
    <div class="col-md-6">
        <label class="form-label" for="estado">Estado</label>
        <select class="form-select" id="estado" name="estado" required>
            <option value="ACTIVO" ${(pageContext.request.method eq 'POST' ? param.estado : comedor.estado) == 'ACTIVO' ? 'selected' : ''}>Activo</option>
            <option value="INACTIVO" ${(pageContext.request.method eq 'POST' ? param.estado : comedor.estado) == 'INACTIVO' ? 'selected' : ''}>Inactivo</option>
        </select>
    </div>
    <div class="col-12">
        <label class="form-label" for="descripcion">Descripción</label>
        <textarea class="form-control" id="descripcion" name="descripcion" rows="3" maxlength="1500" required><c:out value="${pageContext.request.method eq 'POST' ? param.descripcion : comedor.descripcion}"/></textarea>
    </div>
    <div class="col-12">
        <fieldset class="photo-editor" data-photo-editor>
            <legend class="h5">Fotografía del comedor</legend>
            <div class="photo-editor-grid">
                <div class="photo-preview"><ui:fotoComedor id="${comedor.id}" nombre="${empty comedor.nombre ? 'Nuevo comedor' : comedor.nombre}"/></div>
                <div>
                    <label class="form-label" for="foto">Subir o reemplazar fotografía (opcional)</label>
                    <input class="form-control" type="file" id="foto" name="foto" accept="image/jpeg,image/png" aria-describedby="foto-ayuda foto-error">
                    <p id="foto-ayuda" class="form-text">JPG o PNG, máximo 5 MB. Recomendado: horizontal, 1200 × 750 píxeles. Si no seleccionas otra foto, se conserva la actual.</p>
                    <div class="form-check mt-3">
                        <input class="form-check-input" type="checkbox" id="fotoPredeterminada" name="fotoPredeterminada" value="true">
                        <label class="form-check-label" for="fotoPredeterminada">Usar la imagen predeterminada</label>
                    </div>
                    <p id="foto-error" class="small text-danger mt-2" role="status"></p>
                    <p class="form-text mb-0">La fotografía se aplica al pulsar Guardar comedor. Si hay errores en el formulario, vuelve a seleccionar el archivo.</p>
                </div>
            </div>
        </fieldset>
    </div>
    <div class="col-12 d-flex gap-2 mt-4">
        <button class="btn btn-primary" type="submit">Guardar comedor</button>
        <a class="btn btn-outline-secondary" href="${ctx}/admin/comedores">Volver</a>
    </div>
</form>
<%@ include file="/views/common/footer.jspf" %>
