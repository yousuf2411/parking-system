let session = null;
let editingSlotId = null;

// ── Init ──────────────────────────────────────────────────────────────────
document.addEventListener('DOMContentLoaded', () => {
    session = getSession();
    if (!session || session.role === 'user') {
        location.href = 'index.html';
        return;
    }

    document.getElementById('adminInfo').textContent = `${session.role}`;
    document.getElementById('logoutBtn').onclick = () => {
        clearSession();
        location.href = 'index.html';
    };

    document.querySelectorAll('.tab').forEach(btn => {
        btn.addEventListener('click', () => switchTab(btn.dataset.tab));
    });

    loadDashboard();
});

function switchTab(name) {
    document.querySelectorAll('.tab').forEach(b => b.classList.toggle('active', b.dataset.tab === name));
    document.querySelectorAll('.view').forEach(v => v.classList.toggle('active', v.id === 'tab-' + name));
    if (name === 'dashboard') loadDashboard();
    if (name === 'slots')     loadAdminSlots();
    if (name === 'logs')      loadLogs();
}

// ── Dashboard ─────────────────────────────────────────────────────────────
async function loadDashboard() {
    try {
        const d = await apiFetch('/admin/dashboard-summary');
        document.getElementById('summaryCards').innerHTML = `
          <div class="card">
            <div class="clabel">Available Slots</div>
            <div class="cvalue" style="color:var(--green)">${d.available_slots}</div>
          </div>
          <div class="card">
            <div class="clabel">Occupied Slots</div>
            <div class="cvalue" style="color:var(--red)">${d.occupied_slots}</div>
          </div>
          <div class="card">
            <div class="clabel">Active Bookings</div>
            <div class="cvalue" style="color:var(--accent)">${d.active_reservations}</div>
          </div>
          <div class="card">
            <div class="clabel">Today's Revenue</div>
            <div class="cvalue">$${parseFloat(d.today_revenue || 0).toFixed(2)}</div>
          </div>`;
    } catch (e) {
        document.getElementById('summaryCards').innerHTML =
            `<div class="msg msg-err">${e.message}</div>`;
    }
}

// ── Slots ─────────────────────────────────────────────────────────────────
async function loadAdminSlots() {
    try {
        const slots = await apiFetch('/parking/slots');
        const rows = slots.map(s => `
          <tr>
            <td>${s.slot_id}</td>
            <td>${s.slot_number}</td>
            <td>${s.lot_name}</td>
            <td>${s.floor_level}</td>
            <td>${badge(s.status)}</td>
            <td><button onclick="openStatusModal(${s.slot_id},'${s.slot_number}','${s.status}')">Change</button></td>
          </tr>`).join('');

        document.getElementById('adminSlotsTable').innerHTML = `
          <div class="tbl-wrap"><table>
            <thead><tr><th>ID</th><th>Slot</th><th>Lot</th><th>Floor</th><th>Status</th><th></th></tr></thead>
            <tbody>${rows}</tbody>
          </table></div>`;
    } catch (e) {
        document.getElementById('adminSlotsTable').innerHTML =
            `<div class="msg msg-err">${e.message}</div>`;
    }
}

function openStatusModal(slotId, slotNumber, currentStatus) {
    editingSlotId = slotId;
    document.getElementById('statusSlotInfo').textContent =
        `Slot ${slotNumber}  ·  current: ${currentStatus}`;
    document.getElementById('newStatus').value = currentStatus;
    document.getElementById('statusMsg').innerHTML = '';
    document.getElementById('statusOverlay').classList.add('open');
}

function closeStatusModal() {
    document.getElementById('statusOverlay').classList.remove('open');
}

async function submitStatusChange() {
    const status = document.getElementById('newStatus').value;
    try {
        await apiFetch(`/parking/slots/${editingSlotId}/status`, {
            method: 'PUT',
            body: JSON.stringify({ status }),
        });
        showMsg('statusMsg', 'Updated!');
        setTimeout(() => { closeStatusModal(); loadAdminSlots(); }, 900);
    } catch (e) {
        showMsg('statusMsg', e.message, true);
    }
}

// ── Logs ──────────────────────────────────────────────────────────────────
async function loadLogs() {
    try {
        const logs = await apiFetch('/admin/logs');
        const rows = logs.map(l => `
          <tr>
            <td>#${l.booking_id}</td>
            <td>${l.user_name}</td>
            <td>${l.vehicle_number}</td>
            <td>${l.lot_name}</td>
            <td>${l.slot_number}</td>
            <td>${fmtTime(l.entry_time)}</td>
            <td>${fmtTime(l.exit_time)}</td>
            <td>${badge(l.booking_status)}</td>
          </tr>`).join('');

        document.getElementById('logsTable').innerHTML = `
          <div class="tbl-wrap"><table>
            <thead><tr><th>#</th><th>User</th><th>Vehicle</th><th>Lot</th><th>Slot</th><th>Entry</th><th>Exit</th><th>Status</th></tr></thead>
            <tbody>${rows || '<tr><td colspan="8" class="empty">No logs.</td></tr>'}</tbody>
          </table></div>`;
    } catch (e) {
        document.getElementById('logsTable').innerHTML =
            `<div class="msg msg-err">${e.message}</div>`;
    }
}

// ── Reports ───────────────────────────────────────────────────────────────
async function loadReports() {
    const start = document.getElementById('reportStart').value;
    const end   = document.getElementById('reportEnd').value;

    try {
        const [usage, revenue] = await Promise.all([
            apiFetch(`/admin/reports/usage?startDate=${start}&endDate=${end}`),
            apiFetch(`/admin/reports/revenue?startDate=${start}&endDate=${end}`),
        ]);

        const uRows = usage.map(r => `
          <tr>
            <td>${r.lot_name}</td>
            <td>${r.floor_level}</td>
            <td>${r.total_bookings}</td>
            <td>${r.avg_hours ?? '—'}</td>
          </tr>`).join('');
        document.getElementById('usageTable').innerHTML = `
          <div class="tbl-wrap"><table>
            <thead><tr><th>Lot</th><th>Floor</th><th>Total Bookings</th><th>Avg Duration (hrs)</th></tr></thead>
            <tbody>${uRows || '<tr><td colspan="4" class="empty">No data for this period.</td></tr>'}</tbody>
          </table></div>`;

        const rRows = revenue.map(r => `
          <tr>
            <td>${String(r.payment_date || '').slice(0, 10)}</td>
            <td>${r.total_transactions}</td>
            <td>$${parseFloat(r.total_revenue).toFixed(2)}</td>
            <td>$${parseFloat(r.avg_amount).toFixed(2)}</td>
          </tr>`).join('');
        document.getElementById('revenueTable').innerHTML = `
          <div class="tbl-wrap"><table>
            <thead><tr><th>Date</th><th>Transactions</th><th>Total Revenue</th><th>Avg / Transaction</th></tr></thead>
            <tbody>${rRows || '<tr><td colspan="4" class="empty">No revenue data for this period.</td></tr>'}</tbody>
          </table></div>`;
    } catch (e) {
        console.error(e);
    }
}
