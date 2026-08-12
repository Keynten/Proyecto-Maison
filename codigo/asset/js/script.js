document.addEventListener('DOMContentLoaded', function() {
    // Elementos del switcher
    const roleBtns = document.querySelectorAll('.role-btn');
    const rolLoginInput = document.getElementById('rol_login');
    const rolRegisterInput = document.getElementById('rol_register');
    const trabajadorFields = document.getElementById('trabajador-fields');

    // Función para activar un rol y actualizar la interfaz
    function setActiveRole(role) {
        // Actualizar botones
        roleBtns.forEach(btn => {
            btn.classList.toggle('active', btn.dataset.role === role);
        });
        // Actualizar input oculto de login (si existe)
        if (rolLoginInput) rolLoginInput.value = role;
        // Actualizar input oculto de registro (si existe)
        if (rolRegisterInput) rolRegisterInput.value = role;
        // Mostrar/ocultar campos de trabajador (solo en registro)
        if (trabajadorFields) {
            trabajadorFields.style.display = (role === 'trabajador') ? 'block' : 'none';
        }
    }

    // Asignar evento a cada botón del switcher
    roleBtns.forEach(btn => {
        btn.addEventListener('click', function() {
            setActiveRole(this.dataset.role);
        });
    });

    // Si hay un rol activo por defecto, inicializarlo (cliente)
    const activeDefault = document.querySelector('.role-btn.active');
    if (activeDefault) {
        setActiveRole(activeDefault.dataset.role);
    }

    // Validación de contraseñas en tiempo real (solo en register)
    const password = document.getElementById('password_register');
    const confirm = document.getElementById('confirm_password');
    if (password && confirm) {
        confirm.addEventListener('input', function() {
            if (this.value !== password.value) {
                this.setCustomValidity('Las contraseñas no coinciden');
            } else {
                this.setCustomValidity('');
            }
        });
    }
});