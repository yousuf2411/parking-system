let session = null;
let vehicles = [];
let reservingSlotId = null;

// ── Init ──────────────────────────────────────────────────────────────────
document.addEventListener('DOMContentLoaded', async () => {
    session = getSession();
    if (!session || session.role !== 'user') {
        location.href = 'index.html';
        return;
    }

    document.getElementById('logoutBtn').onclick = () => {
        clearSession();
        location.href = 'index.html';
    };

    document.querySelectorAll('.tab').forEach(btn => {
        btn.addEventListener('click', () => switchTab(btn.dataset.tab));
    });

    await loadUserData();
    await loadLots();
    await loadSlots();
});

function switchTab(name) {
    document.querySelectorAll('.tab').forEach(b => b.classList.toggle('active', b.dataset.tab === name));
    document.querySelectorAll('.view').forEach(v => v.classList.toggle('active', v.id === 'tab-' + name));
    if (name === 'bookings') loadBookings();
    if (name === 'billing')  loadBillingHistory();
}

async function loadUserData() {
    const user = await apiFetch(`/users/${session.user_id}`);
    vehicles = user.vehicles || [];
    document.getElementById('userInfo').textContent = user.name;

    const opts = vehicles.map(v =>
        `<option value="${v.vehicle_number}">${v.vehicle_number} – ${v.model || v.vehicle_type}</option>`
    ).join('');
    const placeholder = '<option value="">— no vehicles —</option>';
    ['entryVehicle', 'exitVehicle', 'modalVehicle'].forEach(id => {
        const el = document.getElementById(id);
        if (el) el.innerHTML = opts || placeholder;
    });
}

// ── Find Parking ──────────────────────────────────────────────────────────
async function loadLots() {
    const lots = await apiFetch('/parking/lots');
    const sel = document.getElementById('filterLot');
    lots.forEach(l => {
        const o = document.createElement('option');
        o.value = l.lot_id;
        o.textContent = l.name;
        sel.appendChild(o);
    });
}

async function loadSlots() {
    const lot    = document.getElementById('filterLot').value;
    const status = document.getElementById('filterStatus').value;
    const qs = new URLSearchParams();
    if (lot)    qs.set('lotId', lot);
    if (status) qs.set('status', status);

    const slots = await apiFetch('/parking/slots?' + qs);
    const rows = slots.map(s => `
      <tr>
        <td>${s.slot_number}</td>
        <td>${s.lot_name}</td>
        <td>${s.floor_level}</td>
        <td>${badge(s.status)}</td>
        <td>${s.status === 'Available'
              ? `<button onclick="openReserveModal(${s.slot_id},'${s.slot_number}')">Reserve</button>`
              : ''}</td>
      </tr>`).join('');

    document.getElementById('slotsTable').innerHTML = `
      <div class="tbl-wrap"><table>
        <thead><tr><th>Slot</th><th>Lot</th><th>Floor</th><th>Status</th><th></th></tr></thead>
        <tbody>${rows || '<tr><td colspan="5" class="empty">No slots found.</td></tr>'}</tbody>
      </table></div>`;
}

// ── Reserve Modal ─────────────────────────────────────────────────────────
function openReserveModal(slotId, slotLabel) {
    reservingSlotId = slotId;
    document.getElementById('modalSlotLabel').textContent = slotLabel;

    // pre-fill: tomorrow 09:00 → 13:00
    const base  = new Date(); base.setDate(base.getDate() + 1); base.setHours(9, 0, 0, 0);
    const exit  = new Date(base); exit.setHours(13, 0, 0, 0);
    document.getElementById('modalEntry').value = localDT(base);
    document.getElementById('modalExit').value  = localDT(exit);
    document.getElementById('modalMsg').innerHTML = '';

    document.getElementById('reserveOverlay').classList.add('open');
}

function closeReserveModal() {
    document.getElementById('reserveOverlay').classList.remove('open');
}

function localDT(d) {
    return new Date(d - d.getTimezoneOffset() * 60000).toISOString().slice(0, 16);
}

async function submitReservation() {
    const vehicleNumber = document.getElementById('modalVehicle').value;
    const vehicle = vehicles.find(v => v.vehicle_number === vehicleNumber);
    const entry   = document.getElementById('modalEntry').value;
    const exit    = document.getElementById('modalExit').value;

    if (!vehicle || !entry || !exit)
        return showMsg('modalMsg', 'Fill in all fields.', true);
    if (entry >= exit)
        return showMsg('modalMsg', 'Exit time must be after entry time.', true);

    try {
        const res = await apiFetch('/reservations', {
            method: 'POST',
            body: JSON.stringify({
                userId:            session.user_id,
                vehicleId:         vehicle.vehicle_id,
                slotId:            reservingSlotId,
                expectedEntryTime: entry + ':00',
                expectedExitTime:  exit  + ':00',
            }),
        });
        showMsg('modalMsg', `Booking #${res.booking_id} created!`);
        setTimeout(closeReserveModal, 1500);
    } catch (e) {
        showMsg('modalMsg', e.message, true);
    }
}

// ── My Bookings ───────────────────────────────────────────────────────────
async function loadBookings() {
    const bookings = await apiFetch(`/reservations/user/${session.user_id}`);
    if (!bookings.length) {
        document.getElementById('bookingsTable').innerHTML = '<p class="empty">No bookings yet.</p>';
        return;
    }
    const rows = bookings.map(b => `
      <tr>
        <td>#${b.booking_id}</td>
        <td>${b.slot_number}</td>
        <td>${b.lot_name}</td>
        <td>${b.vehicle_number}</td>
        <td>${fmtTime(b.entry_time)}</td>
        <td>${fmtTime(b.exit_time)}</td>
        <td>${badge(b.booking_status)}</td>
        <td>${['Pending','Active'].includes(b.booking_status)
              ? `<button class="btn-danger" onclick="cancelBooking(${b.booking_id})">Cancel</button>`
              : ''}</td>
      </tr>`).join('');

    document.getElementById('bookingsTable').innerHTML = `
      <div class="tbl-wrap"><table>
        <thead><tr><th>#</th><th>Slot</th><th>Lot</th><th>Vehicle</th><th>Entry</th><th>Exit</th><th>Status</th><th></th></tr></thead>
        <tbody>${rows}</tbody>
      </table></div>`;
}

async function cancelBooking(id) {
    if (!confirm(`Cancel booking #${id}?`)) return;
    try {
        await apiFetch(`/reservations/${id}/cancel`, { method: 'PUT' });
        loadBookings();
    } catch (e) { alert(e.message); }
}

// ── Entry / Exit ──────────────────────────────────────────────────────────
async function recordEntry() {
    const vehicleNumber = document.getElementById('entryVehicle').value;
    const slotId        = parseInt(document.getElementById('entrySlot').value);
    const bookingId     = document.getElementById('entryBookingId').value;

    if (!vehicleNumber || !slotId)
        return showMsg('entryMsg', 'Select a vehicle and enter a Slot ID.', true);

    try {
        const res = await apiFetch('/logs/entry', {
            method: 'POST',
            body: JSON.stringify({
                vehicleNumber,
                slotId,
                bookingId: bookingId ? parseInt(bookingId) : null,
            }),
        });
        showMsg('entryMsg', `Entry recorded! Booking #${res.booking_id} — use this ID in Billing.`);
        // auto-fill billing calc
        document.getElementById('calcBookingId').value = res.booking_id;
        document.getElementById('payBookingId').value  = res.booking_id;
        document.getElementById('entrySlot').value = '';
        document.getElementById('entryBookingId').value = '';
    } catch (e) {
        showMsg('entryMsg', e.message, true);
    }
}

async function recordExit() {
    const vehicleNumber = document.getElementById('exitVehicle').value;
    if (!vehicleNumber) return showMsg('exitMsg', 'Select a vehicle.', true);

    try {
        const res = await apiFetch('/logs/exit', {
            method: 'POST',
            body: JSON.stringify({ vehicleNumber }),
        });
        showMsg('exitMsg', `Exit recorded for booking #${res.booking_id}.`);
    } catch (e) {
        showMsg('exitMsg', e.message, true);
    }
}

// ── Billing ───────────────────────────────────────────────────────────────
async function calculateFee() {
    const id = document.getElementById('calcBookingId').value;
    if (!id) return;

    try {
        const res = await apiFetch(`/billing/calculate?bookingId=${id}`);
        document.getElementById('calcResult').innerHTML =
            `<div class="msg msg-ok">Duration: ${res.hours} hrs &nbsp;|&nbsp; Fee: $${parseFloat(res.amount).toFixed(2)}</div>`;
        document.getElementById('payBookingId').value = id;
        document.getElementById('payAmount').value    = parseFloat(res.amount).toFixed(2);
    } catch (e) {
        document.getElementById('calcResult').innerHTML =
            `<div class="msg msg-err">${e.message}</div>`;
    }
}

async function makePayment() {
    const bookingId = parseInt(document.getElementById('payBookingId').value);
    const amount    = parseFloat(document.getElementById('payAmount').value);
    const method    = document.getElementById('payMethod').value;

    if (!bookingId || isNaN(amount))
        return showMsg('payMsg', 'Booking ID and amount are required.', true);

    try {
        const res = await apiFetch('/billing/pay', {
            method: 'POST',
            body: JSON.stringify({ bookingId, amount, paymentMethod: method }),
        });
        showMsg('payMsg', `Payment #${res.payment_id} processed successfully!`);
        loadBillingHistory();
    } catch (e) {
        showMsg('payMsg', e.message, true);
    }
}

async function loadBillingHistory() {
    const history = await apiFetch(`/billing/history/${session.user_id}`);
    if (!history.length) {
        document.getElementById('billingTable').innerHTML = '<p class="empty">No payments yet.</p>';
        return;
    }
    const rows = history.map(p => `
      <tr>
        <td>#${p.payment_id}</td>
        <td>#${p.booking_id}</td>
        <td>${p.vehicle_number}</td>
        <td>${p.slot_number} – ${p.lot_name}</td>
        <td>$${parseFloat(p.amount).toFixed(2)}</td>
        <td>${p.payment_method}</td>
        <td>${fmtTime(p.payment_time)}</td>
      </tr>`).join('');

    document.getElementById('billingTable').innerHTML = `
      <div class="tbl-wrap"><table>
        <thead><tr><th>Pay#</th><th>Booking</th><th>Vehicle</th><th>Slot</th><th>Amount</th><th>Method</th><th>Time</th></tr></thead>
        <tbody>${rows}</tbody>
      </table></div>`;
}
