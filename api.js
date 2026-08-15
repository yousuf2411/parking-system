const API = 'http://localhost:8000/api';

async function apiFetch(path, opts = {}) {
    const res = await fetch(API + path, {
        headers: { 'Content-Type': 'application/json' },
        ...opts,
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(data.detail || `Error ${res.status}`);
    return data;
}

function getSession()       { return JSON.parse(sessionStorage.getItem('sps') || 'null'); }
function saveSession(data)  { sessionStorage.setItem('sps', JSON.stringify(data)); }
function clearSession()     { sessionStorage.removeItem('sps'); }

function badge(status) {
    const cls = {
        Available:   'bg-green',
        Occupied:    'bg-red',
        Maintenance: 'bg-orange',
        Active:      'bg-blue',
        Pending:     'bg-orange',
        Completed:   'bg-muted',
        Cancelled:   'bg-red',
    };
    return `<span class="badge ${cls[status] || 'bg-muted'}">${status}</span>`;
}

function fmtTime(ts) {
    if (!ts) return '—';
    return String(ts).replace('T', ' ').slice(0, 16);
}

function showMsg(id, text, isErr = false) {
    const el = document.getElementById(id);
    if (!el) return;
    el.innerHTML = `<div class="msg ${isErr ? 'msg-err' : 'msg-ok'}">${text}</div>`;
    setTimeout(() => { el.innerHTML = ''; }, 5000);
}

function tableOrEmpty(html) {
    return html || '<p class="empty">No records found.</p>';
}
