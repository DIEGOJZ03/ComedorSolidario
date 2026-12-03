<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Panel del comedor"/>
<%@ include file="/views/common/header.jspf" %>
<section class="dashboard-welcome">
    <div><p class="eyebrow">Panel de mi comedor</p><h1><c:out value="${comedor.nombre}"/></h1>
    <p>Publica lo que necesitas, revisa las donaciones y registra lo que recibes en tu comedor.</p></div>
    <a class="btn btn-light" href="${ctx}/comedor/necesidades#formulario-necesidad">Publicar una necesidad</a>
</section>
<div class="dashboard-metrics comedor-metrics">
    <a class="metric-card" href="${ctx}/comedor/donaciones?filtro=revisar"><p>Donaciones por revisar</p><strong>${resumenEntregas.revisar}</strong><small>Acepta o rechaza lo que te ofrecen.</small></a>
    <a class="metric-card" href="${ctx}/comedor/donaciones?filtro=recibir"><p>Por confirmar recepción</p><strong>${resumenEntregas.recibir}</strong><small>Confirma solo cuando el aporte haya llegado.</small></a>
    <a class="metric-card" href="${ctx}/comedor/donaciones?filtro=recibidas"><p>Donaciones recibidas</p><strong>${resumenEntregas.recibidas}</strong><small>Consulta cantidades y constancias.</small></a>
    <a class="metric-card" href="${ctx}/comedor/donaciones?filtro=problemas"><p>Problemas en revisión</p><strong>${resumenEntregas.incidencias}</strong><small>Consulta la respuesta en cada donación.</small></a>
</div>
<div class="dashboard-columns">
    <section class="panel" aria-labelledby="avisos-titulo">
        <p class="eyebrow">Tu siguiente paso</p><h2 id="avisos-titulo" class="h3">Avisos pendientes</h2>
        <p class="text-secondary small">Este resumen se actualiza al abrir la página con los datos de tu comedor.</p>
        <c:if test="${resumenEntregas.revisar > 0}"><a class="comedor-notice" href="${ctx}/comedor/donaciones?filtro=revisar"><span class="notice-count">${resumenEntregas.revisar}</span><span><strong>Hay donaciones que necesitan tu respuesta</strong><small>Revisa los productos ofrecidos y decide si los necesita tu comedor.</small></span><span aria-hidden="true">→</span></a></c:if>
        <c:if test="${resumenEntregas.recibir > 0}"><a class="comedor-notice" href="${ctx}/comedor/donaciones?filtro=recibir"><span class="notice-count">${resumenEntregas.recibir}</span><span><strong>Hay aportes pendientes de confirmar</strong><small>Si ya llegaron, registra la cantidad real y la constancia. Si aún no llegaron, espera su entrega.</small></span><span aria-hidden="true">→</span></a></c:if>
        <c:if test="${resumenEntregas.espera > 0}"><a class="comedor-notice" href="${ctx}/comedor/donaciones?filtro=espera"><span class="notice-count">${resumenEntregas.espera}</span><span><strong>El administrador está coordinando entregas</strong><small>Consulta qué paso falta en el recojo o en el punto de acopio.</small></span><span aria-hidden="true">→</span></a></c:if>
        <c:if test="${resumenEntregas.incidencias > 0}"><a class="comedor-notice" href="${ctx}/comedor/donaciones?filtro=problemas"><span class="notice-count">${resumenEntregas.incidencias}</span><span><strong>Tienes problemas reportados por revisar</strong><small>Consulta el problema y la respuesta dentro de la donación.</small></span><span aria-hidden="true">→</span></a></c:if>
        <c:if test="${resumenEntregas.revisar + resumenEntregas.recibir + resumenEntregas.espera + resumenEntregas.incidencias == 0}"><div class="dashboard-empty">No tienes tareas pendientes. Puedes publicar una necesidad o consultar tus recepciones.</div></c:if>
    </section>
    <aside class="focus-card">
        <p class="eyebrow">Necesidades publicadas</p><h2>${necesidadesActivas} ${necesidadesActivas == 1 ? 'activa' : 'activas'}</h2>
        <p>Indica qué productos necesitas y en qué cantidad. Al publicar una necesidad activa, el administrador y los donadores podrán verla.</p>
        <a class="btn btn-primary" href="${ctx}/comedor/necesidades">Gestionar necesidades</a>
    </aside>
</div>
<%@ include file="/views/common/footer.jspf" %>
