const DISTRICTS = ['Naryn', 'At-Bashy', 'Ak-Talaa', 'Jumgal', 'Kochkor'];
const TYPES = ['Electricity', 'Water', 'Heating'];

function validateReport({ district, type, hours }) {
  if (!DISTRICTS.includes(district)) return 'Choose a district';
  if (!TYPES.includes(type)) return 'Choose a type';
  if (hours === '' || hours === null || isNaN(hours)) return 'Enter hours';
  if (Number(hours) < 0) return 'Hours cannot be below 0';
  return null;
}

function isUrgent(type, hours) {
  return type === 'Heating' || Number(hours) > 4;
}

function totalByDistrict(reports) {
  const sums = {};
  reports.forEach(r => {
    sums[r.district] = (sums[r.district] || 0) + Number(r.hours);
  });
  return Object.entries(sums)
    .map(([district, total]) => ({ district, total }))
    .sort((a, b) => b.total - a.total);
}

function averageByType(reports) {
  return TYPES.map(type => {
    const list = reports.filter(r => r.type === type);
    const sum = list.reduce((s, r) => s + Number(r.hours), 0);
    return { type, average: list.length ? sum / list.length : 0, count: list.length };
  });
}
