const $ = (id) => document.getElementById(id);
const escapeHtml = (value) => String(value).replace(/[&<>'"]/g, (char) => ({'&':'&amp;','<':'&lt;','>':'&gt;',"'":'&#39;','"':'&quot;'}[char]));
const initials = (name) => name.split(/\s+/).filter(Boolean).slice(0,2).map((part) => part[0].toUpperCase()).join('') || 'CM';

async function loadHealth() {
  try {
    const response = await fetch('/health');
    const data = await response.json();
    $('healthBadge').textContent = `● Healthy • ${data.database}`;
    $('healthBadge').className = 'badge ok';
    $('appStatus').textContent = data.status;
    $('dbStatus').textContent = data.database;
    $('versionStatus').textContent = data.version;
  } catch {
    $('healthBadge').textContent = '● Health check failed';
    $('healthBadge').className = 'badge bad';
  }
}

async function loadEmployees() {
  try {
    const response = await fetch('/employees');
    if (!response.ok) throw new Error('Unable to load employees');
    const employees = await response.json();
    $('employeeCount').textContent = employees.length;
    $('listCount').textContent = `${employees.length} records`;
    $('employeeList').innerHTML = employees.length ? employees.map((employee) => `
      <article class="employee">
        <div class="avatar">${escapeHtml(initials(employee.name))}</div>
        <div><strong>${escapeHtml(employee.name)}</strong><small>Employee #${escapeHtml(employee.id)}</small></div>
        <span class="dept">${escapeHtml(employee.department)}</span>
      </article>`).join('') : '<p class="empty">No employees yet. Add the first record.</p>';
  } catch (error) {
    $('employeeList').innerHTML = `<p class="empty">${escapeHtml(error.message)}</p>`;
  }
}

async function refresh() { await Promise.all([loadHealth(), loadEmployees()]); }

$('employeeForm').addEventListener('submit', async (event) => {
  event.preventDefault();
  const name = $('nameInput').value.trim();
  const department = $('departmentInput').value.trim();
  $('formMessage').textContent = 'Saving…';
  try {
    const response = await fetch('/employees', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name, department })
    });
    const data = await response.json();
    if (!response.ok) throw new Error(data.error || 'Unable to create employee');
    event.target.reset();
    $('formMessage').textContent = `✅ ${data.name} added successfully.`;
    await loadEmployees();
  } catch (error) {
    $('formMessage').textContent = `⚠️ ${error.message}`;
  }
});

$('refreshBtn').addEventListener('click', refresh);
refresh();
