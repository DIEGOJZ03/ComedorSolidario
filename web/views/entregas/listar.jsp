<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="esComedor" value="${esGestionComedor}"/>
<c:set var="esAdmin" value="${sessionScope.usuarioRol == 'ADMIN'}"/>
<c:set var="esDonador" value="${sessionScope.usuarioRol == 'DONADOR' && !esComedor}"/>
<c:set var="titulo" value="${seccion == 'recepciones' ? 'Recepciones del comedor' : seccion == 'incidencias' ? 'Incidencias de entrega' : esComedor ? 'Donaciones de mi comedor' : esAdmin ? 'Gestión de entregas' : 'Seguimiento de mis donaciones'}"/>
<%@ include file="/views/common/header.jspf" %>
<div class="page-heading">
    <p class="eyebrow">${esComedor ? 'Mi comedor' : esAdmin ? 'Administración' : 'Mis aportes'}</p>
    <h1><c:out value="${titulo}"/></h1>
    <c:choose>
        <c:when test="${seccion == 'recepciones'}"><p class="text-secondary">Consulta lo que llegó al comedor: cantidad real, fecha, persona que recibió y constancia. Aquí se muestran los ingresos registrados; el consumo y las existencias del almacén no se calculan.</p></c:when>
        <c:when test="${seccion == 'incidencias'}"><p class="text-secondary">Aquí aparecen los problemas reportados y la respuesta del administrador. Para reportar uno nuevo, abre la donación correspondiente.</p><a class="btn btn-outline-primary" href="${ctx}/comedor/donaciones">Ir a las donaciones para reportar un problema</a></c:when>
        <c:when test="${esComedor}"><p class="text-secondary">Aquí ves lo que te ofrecen. Revisa las donaciones nuevas y, cuando lleguen al comedor, registra lo recibido. Si hubo un problema, repórtalo en esa misma donación.</p></c:when>
        <c:when test="${esAdmin}"><p class="text-secondary">Coordina el recojo o el traslado desde acopio y revisa las incidencias. La recepción final la confirma el comedor.</p></c:when>
        <c:otherwise><p class="text-secondary">Consulta la respuesta del comedor, la coordinación de la entrega y la cantidad que confirmó haber recibido.</p></c:otherwise>
    </c:choose>
</div>
<c:if test="${seccion == 'donaciones'}">
    <nav class="delivery-filters" aria-label="Filtrar donaciones">
        <c:forTokens var="f" items="${esComedor ? 'todas,revisar,enCurso,recibidas,problemas' : 'todas,revisar,espera,recibir,recibidas,cerradas'}" delims=",">
            <a href="${ctx}${rutaEntregas}?filtro=${f}" class="${filtro == f || (f == 'enCurso' && (filtro == 'espera' || filtro == 'recibir')) ? 'is-selected' : ''}" ${filtro == f ? 'aria-current="page"' : ''}>
                <c:choose><c:when test="${f == 'todas'}">Todas</c:when><c:when test="${f == 'revisar'}">${esComedor ? 'Nuevas: por revisar' : 'Por revisar'}</c:when><c:when test="${f == 'enCurso'}">Aceptadas: por recibir</c:when><c:when test="${f == 'problemas'}">Con problemas</c:when><c:when test="${f == 'espera'}">En coordinación</c:when><c:when test="${f == 'recibir'}">Por confirmar</c:when><c:when test="${f == 'recibidas'}">Recibidas</c:when><c:otherwise>Cerradas</c:otherwise></c:choose>
                <span class="filter-count">${resumenEntregas[f]}</span>
            </a>
        </c:forTokens>
    </nav>
</c:if>
<c:if test="${seccion != 'incidencias'}">
<c:set var="mostradas" value="0"/>
<c:forEach var="d" items="${entregas}">
<c:if test="${filtro == 'todas' || filtro == d.categoria || (filtro == 'enCurso' && (d.categoria == 'espera' || d.categoria == 'recibir')) || (filtro == 'problemas' && d.incidenciaAbierta)}">
<c:set var="mostradas" value="${mostradas + 1}"/>
<article class="panel donation-card my-4 ${esComedor ? 'donation-card-comedor' : ''}" id="donacion-${d.id}" aria-labelledby="titulo-donacion-${d.id}">
    <div class="donation-card-heading">
        <div><p class="eyebrow">Donación #${d.id}</p><h2 class="h4" id="titulo-donacion-${d.id}"><c:out value="${d.descripcion}" default="Aporte al comedor"/></h2></div>
        <span class="delivery-status status-${d.categoria}"><c:out value="${d.etiquetaEstado}"/></span>
    </div>
    <dl class="delivery-data">
        <div><dt>Cantidad ofrecida</dt><dd><c:out value="${d.cantidad}"/> <c:out value="${d.unidad}"/></dd></div>
        <div><dt>Donador</dt><dd><c:out value="${d.donador}"/></dd></div>
        <c:if test="${!esComedor}"><div><dt>Comedor destinatario</dt><dd><c:out value="${d.comedor_nombre}"/></dd></div></c:if>
        <div><dt>Forma de entrega</dt><dd><c:out value="${d.etiquetaModalidad}"/></dd></div>
    </dl>
    <c:if test="${!esComedor && d.paso > 0}"><ol class="delivery-steps" aria-label="Pasos de la entrega">
        <li class="${d.paso > 1 ? 'is-complete' : 'is-current'}">1. Revisar oferta</li><li class="${d.paso > 2 ? 'is-complete' : d.paso == 2 ? 'is-current' : ''}">2. Coordinar entrega</li><li class="${d.paso > 3 ? 'is-complete' : d.paso == 3 ? 'is-current' : ''}">3. Confirmar recepción</li><li class="${d.paso == 4 ? 'is-current' : ''}">4. Recepción registrada</li>
    </ol></c:if>
    <p class="delivery-next"><strong>${d.categoria == 'recibidas' || d.categoria == 'cerradas' ? 'Resultado:' : 'Siguiente paso:'}</strong> <c:out value="${d.siguientePaso}"/></p>
    <c:if test="${not empty d.motivo && empty d.recepcion_id}"><p><strong>Último comentario:</strong> <c:out value="${d.motivo}"/></p></c:if>
    <c:if test="${not empty d.recepcion_id}"><div class="receipt-summary" role="status">
        <h3 class="h5">${d.resultado == 'PARCIAL' ? 'Se recibió una parte de lo ofrecido' : 'Se recibió la cantidad completa'}</h3>
        <p><strong>Cantidad recibida:</strong> <c:out value="${d.cantidad_recibida}"/> <c:out value="${d.unidad}"/> de <c:out value="${d.cantidad}"/> ofrecidos.</p>
        <p><strong>Recibió:</strong> <c:out value="${d.receptor}"/> · <c:out value="${d.fecha_recepcion}"/></p>
        <p><strong>Constancia:</strong> <c:out value="${d.constancia}"/></p><p class="mb-0"><strong>Observaciones:</strong> <c:out value="${d.recepcion_observaciones}"/></p>
    </div></c:if>
    <c:if test="${esComedor && d.categoria == 'revisar'}">
        <form method="post" action="${ctx}${rutaEntregas}" class="delivery-action">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="id" value="${d.id}">
            <h3 class="h5">¿Tu comedor necesita este aporte?</h3>
            <label class="form-label" for="evaluacion-${d.id}">Comentario para el donador</label><textarea id="evaluacion-${d.id}" name="observaciones" class="form-control" maxlength="1000" rows="2" required placeholder="Indica si puedes recibirlo o explica por qué lo rechazas."></textarea>
            <div class="d-flex flex-wrap gap-2 mt-3"><button name="accion" value="aceptar" class="btn btn-primary">Aceptar donación</button><button name="accion" value="rechazar" class="btn btn-outline-danger">Rechazar con motivo</button></div>
        </form>
    </c:if>
    <c:if test="${esComedor && d.puedeRecibir && d.donante_id == sessionScope.usuarioId}"><p class="alert alert-warning mt-3">Esta es tu propia donación. Otro encargado del comedor debe comprobar y confirmar la recepción física; no puedes confirmarla tú.</p></c:if>
    <c:if test="${esComedor && d.puedeRecibir && d.donante_id != sessionScope.usuarioId}">
        <details class="delivery-action"><summary>Ya llegó: registrar lo que recibí</summary>
        <form method="post" action="${ctx}${rutaEntregas}" class="row g-3 mt-2" data-confirm data-confirm-title="Confirmar recepción" data-confirm-label="Guardar recepción" data-confirm-message="Confirma únicamente la cantidad que llegó físicamente a tu comedor. La recepción se registra una sola vez y conserva su constancia.">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="id" value="${d.id}"><input type="hidden" name="accion" value="recibir">
            <div class="col-md-4"><label class="form-label" for="cantidad-${d.id}">Cantidad que recibiste (<c:out value="${d.unidad}"/>)</label><input id="cantidad-${d.id}" name="cantidadRecibida" class="form-control" type="number" min="0.01" step="0.01" max="${d.cantidad}" required><p class="form-text">Como máximo: <c:out value="${d.cantidad}"/> <c:out value="${d.unidad}"/>.</p></div>
            <div class="col-md-8"><label class="form-label" for="constancia-${d.id}">Referencia del acta o cargo de recepción</label><input id="constancia-${d.id}" name="constancia" class="form-control" maxlength="150" required placeholder="Ejemplo: Acta de recepción 015-2026"><p class="form-text">Escribe la referencia del documento que conservas en el comedor.</p></div>
            <div class="col-12"><label class="form-label" for="recepcion-nota-${d.id}">¿En qué estado llegó? / observaciones</label><textarea id="recepcion-nota-${d.id}" name="observaciones" class="form-control" maxlength="1000" rows="2" required></textarea></div>
            <div class="col-12"><label><input type="checkbox" name="confirmacionFisica" required> Confirmo que esta cantidad llegó físicamente a mi comedor y conservo la constancia.</label></div>
            <p class="small text-secondary mb-0">Si recibes menos, se registrará una recepción parcial y se avisará al administrador. Si no recibiste nada, usa ¿Tuviste algún incidente?</p>
            <div class="col-12"><button class="btn btn-success">Guardar recepción</button></div>
        </form></details>
    </c:if>
    <c:if test="${esComedor && !d.incidenciaAbierta}"><details class="delivery-action incident-question"><summary>¿Tuviste algún incidente?</summary>
        <form method="post" action="${ctx}${rutaEntregas}" class="mt-3"><input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="id" value="${d.id}"><input type="hidden" name="accion" value="incidencia"><label class="form-label" for="problema-${d.id}">¿Qué ocurrió?</label><textarea id="problema-${d.id}" name="observaciones" class="form-control" maxlength="1000" rows="2" required placeholder="Ejemplo: el aporte no llegó o los productos llegaron dañados."></textarea><button class="btn btn-outline-danger mt-3">Enviar problema al administrador</button></form>
    </details></c:if>
    <c:if test="${esComedor}"><c:forEach var="i" items="${d.incidencias}"><div class="donation-issues" id="incidencia-${i.id}"><h3 class="h5">${i.estado == 'ABIERTA' ? 'Problema reportado: en revisión' : 'Problema resuelto'}</h3><p><c:out value="${i.detalle}"/></p><c:choose><c:when test="${i.estado == 'RESUELTA'}"><p class="mb-0"><strong>Respuesta del administrador:</strong> <c:out value="${i.resolucion}"/></p></c:when><c:otherwise><p class="mb-0">El administrador todavía no ha registrado una respuesta. Puedes consultarla aquí cuando atienda el problema.</p></c:otherwise></c:choose></div></c:forEach></c:if>
    <c:if test="${!esComedor && d.incidenciaAbierta}"><p class="alert alert-warning mt-3 mb-0">Hay un problema reportado para esta donación. Consulta su estado en <a href="#incidencias">Incidencias</a>.</p></c:if>
    <c:if test="${esAdmin && (d.puedeIngresarAcopio || d.puedeSalirAcopio)}"><form method="post" action="${ctx}${rutaEntregas}" class="delivery-action"><input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="id" value="${d.id}"><label class="form-label" for="acopio-nota-${d.id}">Responsable, referencia del cargo y observaciones del traslado</label><textarea id="acopio-nota-${d.id}" class="form-control" name="observaciones" maxlength="1000" rows="2" required></textarea><button class="btn btn-primary mt-3" name="accion" value="${d.puedeIngresarAcopio ? 'ingreso' : 'salida'}">${d.puedeIngresarAcopio ? 'Registrar ingreso al acopio' : 'Registrar salida hacia el comedor'}</button></form></c:if>
    <c:if test="${esAdmin && d.activo && d.modalidad == 'RECOJO' && d.categoria != 'recibidas' && d.categoria != 'cerradas'}"><a class="btn btn-outline-primary mt-3" href="${ctx}/admin/logistica/recojos">Coordinar recojo con el equipo</a></c:if>
    <c:if test="${esDonador && d.puedeCancelar}"><details class="delivery-action"><summary>Cancelar mi donación</summary><form method="post" action="${ctx}${rutaEntregas}" class="mt-3"><input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="id" value="${d.id}"><input type="hidden" name="accion" value="cancelar"><p class="small text-secondary">Puedes cancelarla antes de que se programe el recojo o quede bajo custodia del equipo.</p><label class="form-label" for="cancelar-nota-${d.id}">Motivo de cancelación</label><textarea id="cancelar-nota-${d.id}" class="form-control" name="observaciones" maxlength="1000" rows="2" required></textarea><button class="btn btn-outline-danger mt-3">Confirmar cancelación</button></form></details></c:if>
</article>
</c:if>
</c:forEach>
<c:if test="${mostradas == 0}"><div class="panel dashboard-empty"><h2 class="h5">${seccion == 'recepciones' ? 'Todavía no hay recepciones registradas' : 'No hay donaciones en esta sección'}</h2><p class="mb-0">${seccion == 'recepciones' ? 'Cuando confirmes un aporte que llegó a tu comedor, aparecerá aquí su constancia.' : 'Puedes elegir otro filtro para consultar el resto de las donaciones.'}</p></div></c:if>
</c:if>
<c:if test="${!esComedor && seccion != 'recepciones'}">
<section class="mt-4" id="incidencias" aria-labelledby="titulo-incidencias"><h2 class="h3" id="titulo-incidencias">Incidencias de entrega <span class="filter-count">${resumenEntregas.incidencias} abiertas</span></h2>
<c:forEach var="i" items="${incidencias}"><article class="panel my-3"><div class="donation-card-heading"><h3 class="h5">Problema #${i.id} · Donación #${i.donacion_id}</h3><span class="delivery-status ${i.estado == 'ABIERTA' ? 'status-espera' : 'status-recibidas'}">${i.estado == 'ABIERTA' ? 'En revisión por el administrador' : 'Resuelta'}</span></div><p><c:out value="${i.detalle}"/></p>
<c:choose><c:when test="${i.estado == 'RESUELTA'}"><div class="receipt-summary"><strong>Respuesta del administrador:</strong> <c:out value="${i.resolucion}"/><p class="small mb-0">Fecha de respuesta: <c:out value="${i.fecha_resolucion}"/></p></div></c:when><c:otherwise><p class="text-secondary">El administrador aún no ha registrado una respuesta.</p></c:otherwise></c:choose>
<c:if test="${esAdmin && i.estado == 'ABIERTA'}"><form method="post" action="${ctx}${rutaEntregas}"><input type="hidden" name="csrf" value="${sessionScope.csrf}"><input type="hidden" name="id" value="${i.id}"><input type="hidden" name="accion" value="resolver"><label class="form-label" for="resolver-${i.id}">Respuesta y resultado de la revisión</label><textarea id="resolver-${i.id}" name="observaciones" maxlength="1000" rows="2" class="form-control" required></textarea><button class="btn btn-primary mt-3">Guardar respuesta y resolver</button></form></c:if></article></c:forEach>
<c:if test="${empty incidencias}"><div class="panel dashboard-empty">No hay problemas reportados para tus donaciones.</div></c:if></section>
</c:if>
<details class="panel my-4 delivery-history"><summary>Ver historial de actuaciones</summary><p class="small text-secondary mt-3">Registro de quién realizó cada acción. La constancia de recepción se consulta en la donación.</p><div class="table-responsive"><table class="table"><thead><tr><th>Donación</th><th>Fecha</th><th>Responsable / rol</th><th>Acción registrada</th><th>Comentario</th></tr></thead><tbody><c:forEach var="e" items="${eventos}"><tr><td>#${e.donacion_id}</td><td><c:out value="${e.fecha}"/></td><td><c:out value="${e.actor}"/> / <c:out value="${e.rol}"/></td><td><c:out value="${e.estado}"/></td><td><c:out value="${e.motivo}"/></td></tr></c:forEach><c:if test="${empty eventos}"><tr><td colspan="5">Todavía no hay actuaciones registradas.</td></tr></c:if></tbody></table></div></details>
<%@ include file="/views/common/footer.jspf" %>
