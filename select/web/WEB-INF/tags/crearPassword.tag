<%@ tag pageEncoding="UTF-8" %>
<div class="col-md-6" data-password-pair>
    <label class="form-label" for="password">Contraseña</label>
    <div class="password-wrapper">
        <input class="form-control" id="password" name="password" type="password" minlength="8" maxlength="128" required autocomplete="new-password" aria-describedby="ayuda-password">
        <button type="button" class="btn-password-toggle" data-toggle-password aria-label="Mostrar contraseña" title="Mostrar contraseña"><svg class="icon-eye" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-10 7-10 7Z"/><circle cx="12" cy="12" r="3"/></svg><svg class="icon-eye-off" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M3 3l18 18M10 5a12 12 0 0 1 12 7s-4 7-10 7S2 12 2 12a19 19 0 0 1 4-5"/></svg></button>
    </div>
    <p class="form-text" id="ayuda-password">Usa entre 8 y 128 caracteres.</p>
    <label class="form-label mt-2" for="confirmacion">Repite la contraseña</label>
    <div class="password-wrapper">
        <input class="form-control" id="confirmacion" name="confirmacion" type="password" minlength="8" maxlength="128" required autocomplete="new-password" aria-describedby="coincidencia-password">
        <button type="button" class="btn-password-toggle" data-toggle-password aria-label="Mostrar contraseña" title="Mostrar contraseña"><svg class="icon-eye" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-10 7-10 7Z"/><circle cx="12" cy="12" r="3"/></svg><svg class="icon-eye-off" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M3 3l18 18M10 5a12 12 0 0 1 12 7s-4 7-10 7S2 12 2 12a19 19 0 0 1 4-5"/></svg></button>
    </div>
    <p class="form-text" id="coincidencia-password" data-password-message role="status" aria-live="polite">Escribe la misma contraseña en ambos campos.</p>
</div>
