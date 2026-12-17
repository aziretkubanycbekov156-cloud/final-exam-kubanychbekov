// Supabase connection (only the public key, never the secret one)
const SUPABASE_URL = 'PASTE_PROJECT_URL_HERE';
const SUPABASE_KEY = 'PASTE_PUBLISHABLE_KEY_HERE';
const db = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

const form = document.getElementById('report-form');
const districtSelect = document.getElementById('district');
const messageEl = document.getElementById('message');
const totalsEl = document.getElementById('totals');
const averagesEl = document.getElementById('averages');
const listEl = document.getElementById('list');

// Fill the district dropdown from logic.js
DISTRICTS.forEach(d => {
  const opt = document.createElement('option');
  opt.value = d;
  opt.textContent = d;
  districtSelect.appendChild(opt);
});

function showMessage(text, kind) {
  messageEl.textContent = text;
  messageEl.className = kind;
}

function showState(el, text, kind) {
  el.innerHTML = '<p class="state ' + (kind || '') + '">' + text + '</p>';
}

async function loadReports() {
  showState(totalsEl, 'Loading...');
  showState(averagesEl, 'Loading...');
  showState(listEl, 'Loading...');

  const { data, error } = await db
    .from('outages')
    .select('*')
    .order('created_at', { ascending: false });

  if (error) {
    showState(totalsEl, 'Could not load data', 'error');
    showState(averagesEl, 'Could not load data', 'error');
    showState(listEl, 'Could not load data: ' + error.message, 'error');
    return;
  }

  if (data.length === 0) {
    showState(totalsEl, 'No reports yet');
    showState(averagesEl, 'No reports yet');
    showState(listEl, 'No reports yet. Be the first to report.');
    return;
  }

  // Total hours per district, worst first
  totalsEl.innerHTML = totalByDistrict(data)
    .map(t => '<div class="row"><span>' + t.district + '</span><strong>' + t.total + ' h</strong></div>')
    .join('');

  // Average hours per type (special rule)
  averagesEl.innerHTML = averageByType(data)
    .map(a => '<div class="row"><span>' + a.type + ' (' + a.count + ' reports)</span><strong>' +
      (a.count ? a.average.toFixed(1) + ' h' : '-') + '</strong></div>')
    .join('');

  // All reports, newest first
  listEl.innerHTML = data
    .map(r => {
      const urgent = isUrgent(r.type, r.hours);
      return '<div class="row"><span>' + r.district + ' - ' + r.type + ' - ' + r.hours + ' h</span>' +
        '<span class="badge ' + (urgent ? 'urgent' : 'normal') + '">' + (urgent ? 'Urgent' : 'Normal') + '</span></div>';
    })
    .join('');
}

form.addEventListener('submit', async (e) => {
  e.preventDefault();
  const report = {
    district: districtSelect.value,
    type: document.getElementById('type').value,
    hours: document.getElementById('hours').value
  };

  // Business rules live in logic.js
  const problem = validateReport(report);
  if (problem) {
    showMessage(problem, 'error');
    return;
  }

  const button = form.querySelector('button');
  button.disabled = true;
