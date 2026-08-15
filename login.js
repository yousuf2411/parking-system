document.addEventListener('DOMContentLoaded', () => {
    const s = getSession();
    if (s) {
        location.href = s.role === 'user' ? 'user.html' : 'admin.html';
        return;
    }

    document.getElementById('loginBtn').onclick    = doLogin;
    document.getElementById('regBtn').onclick      = doRegister;
    document.getElementById('showReg').onclick     = () => toggle(false);
    document.getElementById('showLogin').onclick   = () => toggle(true);
    document.getElementById('loginPassword').addEventListener('keydown', e => {
        if (e.key === 'Enter') doLogin();
    });
});

function toggle(showLogin) {
    document.getElementById('loginSection').style.display = showLogin ? '' : 'none';
    document.getElementById('regSection').style.display   = showLogin ? 'none' : '';
}

async function doLogin() {
    const email    = document.getElementById('loginEmail').value.trim();
    const password = document.getElementById('loginPassword').value;
    if (!email || !password) return showMsg('loginMsg', 'Enter email and password.', true);

    try {
        const data = await apiFetch('/auth/login', {
            method: 'POST',
            body: JSON.stringify({ email, password }),
        });
        saveSession(data);
        location.href = data.role === 'user' ? 'user.html' : 'admin.html';
    } catch (e) {
        showMsg('loginMsg', e.message, true);
    }
}

async function doRegister() {
    const name     = document.getElementById('regName').value.trim();
    const email    = document.getElementById('regEmail').value.trim();
    const password = document.getElementById('regPassword').value;
    const phone    = document.getElementById('regPhone').value.trim();
    const vehicle  = document.getElementById('regVehicle').value.trim();

    if (!name || !email || !password)
        return showMsg('regMsg', 'Name, email and password are required.', true);

    try {
        await apiFetch('/auth/register', {
            method: 'POST',
            body: JSON.stringify({
                name, email, password,
                phone: phone || null,
                vehicle_number: vehicle || null,
            }),
        });
        showMsg('regMsg', 'Registered! Redirecting to login…');
        setTimeout(() => {
            toggle(true);
            document.getElementById('loginEmail').value = email;
        }, 1500);
    } catch (e) {
        showMsg('regMsg', e.message, true);
    }
}
