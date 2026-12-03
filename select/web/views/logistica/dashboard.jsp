<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Logística"/>
<%@ include file="/views/common/header.jspf" %>
<%@ include file="/views/logistica/nav-admin.jspf" %>
<div class="page-heading">
    <p class="eyebrow">Administración</p>
    <h1>Panel de logística</h1>
    <p class="text-secondary">Organiza los puntos de acopio, coordina los recojos y agrupa las solicitudes en rutas desde un solo lugar.</p>
</div>
<div class="row g-3 mb-4">
    <div class="col-sm-6 col-xl-3"><article class="metric-card h-100"><p>Puntos de acopio activos</p><strong>${puntosActivos}</strong><small>Lugares habilitados para recibir aportes</small></article></div>
    <div class="col-sm-6 col-xl-3"><article class="metric-card h-100"><p>Solicitudes por revisar</p><strong>${solicitudesPendientes}</strong><small>Recojos que requieren coordinación</small></article></div>
    <div class="col-sm-6 col-xl-3"><article class="metric-card h-100"><p>Recojos programados</p><strong>${recojosProgramados}</strong><small>Con fecha y responsable asignados</small></article></div>
    <div class="col-sm-6 col-xl-3"><article class="metric-card h-100"><p>Rutas activas</p><strong>${rutasActivas}</strong><small>Planificadas o en proceso</small></article></div>
</div>
<section class="mb-4" aria-labelledby="modulos-logistica">
    <h2 class="h4" id="modulos-logistica">¿Qué necesitas gestionar?</h2>
    <div class="module-grid">
        <a class="module-card" href="${ctx}/admin/logistica/puntos"><span><strong>Puntos de acopio</strong><small>Registra y administra direcciones, horarios y responsables de los lugares de recepción.</small></span><span aria-hidden="true">&rarr;</span></a>
        <a class="module-card" href="${ctx}/admin/logistica/recojos"><span><strong>Solicitudes de recojo</strong><small>Revisa lo solicitado por los donadores, programa el recojo y registra su avance.</small></span><span aria-hidden="true">&rarr;</span></a>
        <a class="module-card" href="${ctx}/admin/logistica/rutas"><span><strong>Rutas de recojo</strong><small>Agrupa solicitudes por distrito, fecha y responsable; organiza el orden de las paradas.</small></span><span aria-hidden="true">&rarr;</span></a>
    </div>
</section>
<div class="row g-4">
    <div class="col-lg-6"><section class="panel h-100">
        <h2 class="h4">Solicitudes pendientes</h2>
        <p class="text-secondary">Hasta cinco solicitudes que todavía necesitan revisión.</p>
        <c:forEach var="solicitud" items="${solicitudesPorAtender}">
            <div class="border-bottom py-3">
                <h3 class="h6">Solicitud #${solicitud.id} · <c:out value="${solicitud.donador}"/></h3>
                <p class="small mb-2"><c:out value="${solicitud.distrito}"/> &rarr; <c:out value="${solicitud.comedor}"/><br>Fecha solicitada: <c:out value="${solicitud.fechaPreferida}"/></p>
                <a class="text-link" href="${ctx}/admin/logistica/recojos?estado=SOLICITADO#solicitud-${solicitud.id}">Revisar solicitud &rarr;</a>
            </div>
        </c:forEach>
        <c:if test="${empty solicitudesPorAtender}"><p class="dashboard-empty">No hay solicitudes pendientes de revisión.</p></c:if>
        <a class="btn btn-outline-primary mt-3" href="${ctx}/admin/logistica/recojos">Ver todas las solicitudes</a>
    </section></div>
    <div class="col-lg-6"><section class="panel h-100">
        <h2 class="h4">Rutas por gestionar</h2>
        <p class="text-secondary">Hasta cinco rutas planificadas o en proceso.</p>
        <c:forEach var="ruta" items="${rutasPorAtender}">
            <div class="border-bottom py-3">
                <h3 class="h6">Ruta #${ruta.id} · <c:out value="${ruta.distrito}"/></h3>
                <p class="small mb-2"><c:out value="${ruta.fecha}"/> · <c:out value="${ruta.horario}"/><br>Responsable: <c:out value="${ruta.responsable}"/> · ${ruta.estado == 'PLANIFICADA' ? 'Planificada' : 'En proceso'}</p>
                <a class="text-link" href="${ctx}/admin/logistica/rutas?id=${ruta.id}">Gestionar ruta &rarr;</a>
            </div>
        </c:forEach>
        <c:if test="${empty rutasPorAtender}"><p class="dashboard-empty">No hay rutas activas por gestionar.</p></c:if>
        <a class="btn btn-outline-primary mt-3" href="${ctx}/admin/logistica/rutas">Ver todas las rutas</a>
    </section></div>
</div>
<%@ include file="/views/common/footer.jspf" %>
