<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="es_PE"/>
<c:set var="titulo" value="Necesidades y productos"/>
<%@ include file="/views/common/header.jspf" %>
<div class="page-heading d-flex flex-wrap justify-content-between align-items-end gap-3">
    <div>
        <p class="eyebrow">Administración</p>
        <h1>Necesidades y productos</h1>
        <p class="text-secondary mb-0">Gestiona las necesidades de los comedores y el catálogo de productos disponibles para donar desde una sola vista.</p>
    </div>
    <div class="d-flex flex-wrap gap-2">
        <a class="btn btn-primary" href="${ctx}/admin/necesidades/formulario">+ Crear necesidad</a>
        <a class="btn btn-outline-primary" href="#catalogo">Ir al catálogo de productos</a>
    </div>
</div>
<form method="get" action="${ctx}/admin/necesidades" class="panel row g-3 mb-4">
    <div class="col-md-8">
        <label for="comedorId" class="form-label">Filtrar por comedor</label>
        <select name="comedorId" id="comedorId" class="form-select">
            <option value="">Todos</option>
            <c:forEach var="c" items="${comedores}">
                <option value="${c.id}" ${param.comedorId == c.id ? "selected" : ""}><c:out value="${c.nombre}"/></option>
            </c:forEach>
        </select>
    </div>
    <div class="col-md-4 d-flex align-items-end">
        <button class="btn btn-primary">Filtrar</button>
    </div>
</form>
<div class="panel table-responsive">
    <table class="table align-middle" data-order-exclude="Necesidad">
        <thead>
            <tr>
                <th>Comedor</th>
                <th>Necesidad</th>
                <th>Cantidad</th>
                <th>Prioridad</th>
                <th>Estado</th>
                <th>Acciones</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="n" items="${necesidades}">
                <tr>
                    <td><c:out value="${n.comedorNombre}"/></td>
                    <td><c:out value="${n.nombre}"/></td>
                    <td>${n.cantidadNecesaria} <c:out value="${n.unidad}"/></td>
                    <td><c:out value="${n.prioridad}"/></td>
                    <td><c:set var="estado" value="${n.estado}"/><%@ include file="/views/common/badge.jspf" %></td>
                    <td>
                        <div class="action-group">
                            <a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/necesidades/detalle?id=${n.id}">Ver</a>
                            <a class="btn btn-sm btn-outline-primary" href="${ctx}/admin/necesidades/formulario?id=${n.id}">Editar</a>
                            <form method="post" action="${ctx}/admin/necesidades" data-confirm
                                  data-confirm-title="${n.estado == 'ACTIVA' ? 'Desactivar registro' : 'Reactivar registro'}"
                                  data-confirm-label="${n.estado == 'ACTIVA' ? 'Desactivar' : 'Reactivar'}"
                                  data-confirm-message="${n.estado == 'ACTIVA' ? 'El registro quedará inactivo. Se conservarán sus datos y podrás reactivarlo.' : 'El registro volverá a estar activo con sus datos conservados.'}">
                                <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                <input type="hidden" name="accion" value="estado">
                                <input type="hidden" name="id" value="${n.id}">
                                <input type="hidden" name="estado" value="${n.estado == 'ACTIVA' ? 'INACTIVA' : 'ACTIVA'}">
                                <button class="btn btn-sm btn-outline-secondary" type="submit">${n.estado == 'ACTIVA' ? 'Desactivar' : 'Reactivar'}</button>
                            </form>
                            <form method="post" action="${ctx}/admin/necesidades" data-confirm
                                  data-confirm-title="Eliminar definitivamente" data-confirm-label="Eliminar definitivamente"
                                  data-confirm-message="Se borrará de la base de datos el registro #${n.id}. Esta acción no se puede deshacer ni reactivar. Si tiene registros relacionados, el borrado será rechazado. ¿Deseas continuar?">
                                <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                <input type="hidden" name="accion" value="eliminar">
                                <input type="hidden" name="id" value="${n.id}">
                                <button class="btn btn-sm btn-outline-danger" type="submit">Eliminar</button>
                            </form>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty necesidades}">
                <tr>
                    <td colspan="6">No hay necesidades registradas.</td>
                </tr>
            </c:if>
        </tbody>
    </table>
</div>

<section id="catalogo" class="mt-5 pt-3 border-top">
    <div class="page-heading d-flex flex-wrap justify-content-between align-items-end gap-3 mb-3">
        <div>
            <p class="eyebrow">Catálogo</p>
            <h2 class="h3 mb-1">Productos y totales solicitados</h2>
            <p class="text-secondary mb-0">Administra el catálogo disponible para donar (Alimentos y Utensilios) y revisa cuánto solicitan los comedores activos.</p>
        </div>
        <a class="btn btn-outline-primary" href="${ctx}/admin/productos/formulario">+ Nuevo producto en ventana</a>
    </div>

    <div class="panel mb-4">
        <h3 class="h5 mb-3">${not empty productoForm and productoForm.id != 0 ? 'Editar producto del catálogo' : 'Agregar producto al catálogo'}</h3>
        <form method="post" action="${ctx}/admin/productos" class="row g-3">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <input type="hidden" name="accion" value="guardar">
            <input type="hidden" name="origen" value="listar">
            <input type="hidden" name="id" value="${empty productoForm ? 0 : productoForm.id}">
            <div class="col-md-4">
                <label class="form-label" for="prod-nombre">Nombre del producto</label>
                <input class="form-control" id="prod-nombre" name="nombre" type="text" maxlength="100" placeholder="Ej. Arroz, Ollas medianas, Aceite..." required value='<c:out value="${not empty productoForm ? productoForm.nombre : ''}"/>'>
            </div>
            <div class="col-md-3">
                <label class="form-label" for="prod-unidad">Unidad asignada</label>
                <c:set var="unidadSel" value="${not empty productoForm ? productoForm.unidad : 'kg'}"/>
                <select class="form-select" id="prod-unidad" name="unidad" required>
                    <option value="kg" ${unidadSel == 'kg' ? 'selected' : ''}>Kg (kilogramos)</option>
                    <option value="litros" ${unidadSel == 'litros' ? 'selected' : ''}>Litros</option>
                    <option value="unidades" ${unidadSel == 'unidades' ? 'selected' : ''}>Unidades</option>
                    <option value="cajas" ${unidadSel == 'cajas' ? 'selected' : ''}>Cajas</option>
                </select>
            </div>
            <div class="col-md-2">
                <label class="form-label" for="prod-estado">Estado</label>
                <c:set var="estadoSel" value="${not empty productoForm and not empty productoForm.estado ? productoForm.estado : 'ACTIVO'}"/>
                <select class="form-select" id="prod-estado" name="estado" required>
                    <option value="ACTIVO" ${estadoSel == 'ACTIVO' ? 'selected' : ''}>ACTIVO</option>
                    <option value="INACTIVO" ${estadoSel == 'INACTIVO' ? 'selected' : ''}>INACTIVO</option>
                </select>
            </div>
            <div class="col-md-3 d-flex align-items-end gap-2">
                <button class="btn btn-primary w-100" type="submit">${not empty productoForm and productoForm.id != 0 ? 'Actualizar producto' : 'Guardar producto'}</button>
                <c:if test="${not empty productoForm and productoForm.id != 0}">
                    <a class="btn btn-outline-secondary" href="${ctx}/admin/necesidades#catalogo">Cancelar</a>
                </c:if>
            </div>
            <div class="col-12">
                <label class="form-label" for="prod-descripcion">Descripción / presentación recomendada</label>
                <input class="form-control" id="prod-descripcion" name="descripcion" type="text" maxlength="1000" placeholder="Ej. Bolsas o sacos sellados, utensilios en buen estado..." required value='<c:out value="${not empty productoForm ? productoForm.descripcion : ''}"/>'>
            </div>
        </form>
    </div>

    <div class="panel table-responsive mb-4">
        <table class="table align-middle">
            <thead>
                <tr>
                    <th>Producto</th>
                    <th>Categoría</th>
                    <th>Unidad</th>
                    <th>Total solicitado</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="p" items="${productos}">
                    <c:set var="resumenP" value="${totalesProducto[p.id]}"/>
                    <tr>
                        <td>
                            <strong><c:out value="${p.nombre}"/></strong>
                            <small class="d-block text-secondary"><c:out value="${p.descripcion}"/></small>
                        </td>
                        <td><c:out value="${p.categoria}"/></td>
                        <td><c:out value="${p.unidad}"/></td>
                        <td class="text-nowrap">
                            <c:choose>
                                <c:when test="${not empty resumenP}">
                                    <fmt:formatNumber value="${resumenP.cantidadTotal}" minFractionDigits="2" maxFractionDigits="2"/> <c:out value="${resumenP.unidad}"/>
                                    <c:if test="${resumenP.unidad == 'litros'}">
                                        <small class="d-block text-secondary"><fmt:formatNumber value="${resumenP.envases20Litros}" maxFractionDigits="0"/> envases de 20 L<c:if test="${resumenP.litrosRestantes > 0}"> + <fmt:formatNumber value="${resumenP.litrosRestantes}" minFractionDigits="0" maxFractionDigits="2"/> L</c:if></small>
                                    </c:if>
                                </c:when>
                                <c:otherwise><span class="text-secondary">0.00 <c:out value="${p.unidad}"/></span></c:otherwise>
                            </c:choose>
                        </td>
                        <td><c:set var="estado" value="${p.estado}"/><%@ include file="/views/common/badge.jspf" %></td>
                        <td>
                            <div class="action-group">
                                <a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/productos/detalle?id=${p.id}">Ver</a>
                                <a class="btn btn-sm btn-outline-primary" href="${ctx}/admin/necesidades?editarProducto=${p.id}#catalogo">Editar</a>
                                <c:if test="${not empty resumenP}">
                                    <c:url var="distUrl" value="/admin/productos/distribucion">
                                        <c:param name="nombre" value="${resumenP.nombre}"/>
                                        <c:param name="unidad" value="${resumenP.unidad}"/>
                                    </c:url>
                                    <a class="btn btn-sm btn-outline-info" href="<c:out value='${distUrl}'/>">Distribución</a>
                                </c:if>
                                <form method="post" action="${ctx}/admin/productos" data-confirm
                                      data-confirm-title="${p.estado == 'ACTIVO' ? 'Desactivar producto' : 'Reactivar producto'}"
                                      data-confirm-label="${p.estado == 'ACTIVO' ? 'Desactivar' : 'Reactivar'}"
                                      data-confirm-message="${p.estado == 'ACTIVO' ? 'El producto quedará inactivo en el catálogo de donación.' : 'El producto volverá a mostrarse en el catálogo.'}">
                                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                    <input type="hidden" name="accion" value="estado">
                                    <input type="hidden" name="id" value="${p.id}">
                                    <input type="hidden" name="estado" value="${p.estado == 'ACTIVO' ? 'INACTIVO' : 'ACTIVO'}">
                                    <button class="btn btn-sm btn-outline-secondary" type="submit">${p.estado == 'ACTIVO' ? 'Desactivar' : 'Reactivar'}</button>
                                </form>
                                <form method="post" action="${ctx}/admin/productos" data-confirm
                                      data-confirm-title="Eliminar definitivamente" data-confirm-label="Eliminar definitivamente"
                                      data-confirm-message="Se borrará el producto #${p.id} de la base de datos. Si tiene necesidades vinculadas, será rechazado.">
                                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                    <input type="hidden" name="accion" value="eliminar">
                                    <input type="hidden" name="id" value="${p.id}">
                                    <button class="btn btn-sm btn-outline-danger" type="submit">Eliminar</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty productos}"><tr><td colspan="6">No hay productos registrados.</td></tr></c:if>
            </tbody>
        </table>
    </div>

    <c:if test="${not empty solicitadosSinCatalogo}">
        <div class="panel table-responsive">
            <h3 class="h5 mb-3">Otros productos solicitados en necesidades (sin ficha en catálogo)</h3>
            <table class="table align-middle mb-0">
                <thead><tr><th>Producto</th><th>Cantidad total</th><th>Acciones</th></tr></thead>
                <tbody>
                    <c:forEach var="extra" items="${solicitadosSinCatalogo}">
                        <tr>
                            <td><strong><c:out value="${extra.nombre}"/></strong></td>
                            <td class="text-nowrap"><fmt:formatNumber value="${extra.cantidadTotal}" minFractionDigits="2" maxFractionDigits="2"/> <c:out value="${extra.unidad}"/></td>
                            <td>
                                <c:url var="extraUrl" value="/admin/productos/distribucion">
                                    <c:param name="nombre" value="${extra.nombre}"/>
                                    <c:param name="unidad" value="${extra.unidad}"/>
                                </c:url>
                                <a class="btn btn-sm btn-outline-primary" href="<c:out value='${extraUrl}'/>">Ver distribución</a>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </c:if>
</section>
<%@ include file="/views/common/footer.jspf" %>
