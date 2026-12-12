// Demo data matching the Khadamni design mockups.
// Demo logins (password for all: password123):
//   Job seeker: amira@example.com
//   Employer:   hr@northstudio.com
const fs = require('fs');
const path = require('path');
const { hashPassword } = require('./auth');

// A tiny valid PDF so the seeded applicants have a CV to open.
function samplePdf(name) {
  const text = `Curriculum Vitae - ${name}`.replace(/[()\\]/g, '');
  const stream = `BT /F1 18 Tf 72 720 Td (${text}) Tj ET`;
  const objs = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>',
    `<< /Length ${stream.length} >>\nstream\n${stream}\nendstream`,
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  let out = '%PDF-1.4\n';
  const offsets = [];
  objs.forEach((o, i) => {
    offsets.push(out.length);
    out += `${i + 1} 0 obj\n${o}\nendobj\n`;
  });
  const xref = out.length;
  out += `xref\n0 ${objs.length + 1}\n0000000000 65535 f \n`;
  offsets.forEach((o) => (out += String(o).padStart(10, '0') + ' 00000 n \n'));
  out += `trailer\n<< /Size ${objs.length + 1} /Root 1 0 R >>\nstartxref\n${xref}\n%%EOF\n`;
  return Buffer.from(out, 'latin1');
}

module.exports = function seed(uploadDir) {
  const now = Date.now();
  const at = (minutesAgo) => new Date(now - minutesAgo * 60000).toISOString();
  const password = hashPassword('password123');

  const user = (id, role, fullName, email, extra = {}) => ({
    id,
    role,
    fullName,
    email,
    phone: '',
    skills: '',
    companyName: '',
    avatarUrl: null,
    passwordHash: password,
    createdAt: at(10000),
    ...extra,
  });

  const users = [
    user('u1', 'job_seeker', 'Amira Ben Salem', 'amira@example.com', {
      phone: '+216 20 123 456',
      skills: 'Product design, Figma, user research',
    }),
    user('e1', 'employer', 'Amira Ben Salem', 'hr@northstudio.com', {
      phone: '+216 20 123 456',
      companyName: 'North Studio',
    }),
    user('e2', 'employer', 'Sami Jaziri', 'jobs@bloomlabs.io', { companyName: 'Bloom Labs' }),
    user('u2', 'job_seeker', 'Yasmine Trabelsi', 'yasmine@example.com', {
      skills: 'UI design, Figma, prototyping',
    }),
    user('u3', 'job_seeker', 'Omar Mansour', 'omar@example.com', {
      skills: 'Product design, research, design systems',
    }),
    user('u4', 'job_seeker', 'Nour Gharbi', 'nour@example.com', {
      skills: 'Visual design, branding, illustration',
    }),
  ];

  const opportunities = [
    {
      id: 'o1',
      title: 'Junior Product Designer',
      company: 'North Studio',
      organizationType: 'Company',
      location: 'Algeria',
      workMode: 'Hybrid',
      type: 'Full-time',
      aboutCompany:
        'North Studio is a digital product company focused on useful, human-centered experiences.',
      description:
        'Join our product team to create thoughtful, accessible digital experiences for growing businesses.',
      skills: ['Figma', 'UI design', 'prototyping', 'communication'],
      contactEmail: 'careers@northstudio.com',
      employerId: 'e1',
      status: 'Active',
      createdAt: at(60),
    },
    {
      id: 'o2',
      title: 'Brand Identity Project',
      company: 'Luna Café',
      organizationType: 'Small business',
      location: 'Remote',
      workMode: 'Remote',
      type: 'Freelance',
      aboutCompany:
        'Luna Café is a specialty coffee shop growing into its second and third locations.',
      description:
        'Design a complete brand identity: logo, colour palette, menu layout and signage.',
      skills: ['Branding', 'Illustration', 'Typography'],
      contactEmail: 'hello@lunacafe.tn',
      employerId: 'e1',
      status: 'Active',
      createdAt: at(120),
    },
    {
      id: 'o3',
      title: 'Marketing Intern',
      company: 'Bloom Labs',
      organizationType: 'Startup',
      location: 'Algiers',
      workMode: 'On-site',
      type: 'Internship',
      aboutCompany:
        'Bloom Labs builds e-commerce tools for small businesses across North Africa.',
      description:
        'Support the marketing team with social media content, campaign reporting and market research.',
      skills: ['Social media', 'Copywriting', 'Canva', 'research'],
      contactEmail: 'jobs@bloomlabs.io',
      employerId: 'e2',
      status: 'Active',
      createdAt: at(180),
    },
  ];

  // Seed applicants for "Junior Product Designer", each with a sample CV.
  const applications = [
    ['u2', 'Pending'],
    ['u3', 'Reviewed'],
    ['u4', 'Pending'],
  ].map(([userId, status], i) => {
    const u = users.find((x) => x.id === userId);
    const file = `seed_cv_${userId}.pdf`;
    if (uploadDir) fs.writeFileSync(path.join(uploadDir, file), samplePdf(u.fullName));
    return {
      id: `a_seed${i + 1}`,
      opportunityId: 'o1',
      userId,
      fullName: u.fullName,
      email: u.email,
      coverMessage: '',
      cvUrl: `/uploads/${file}`,
      cvFileName: `${u.fullName.replace(/\s+/g, '_')}_CV.pdf`,
      status,
      createdAt: at(30 + i * 5),
    };
  });

  return { users, opportunities, applications, sessions: [], deviceTokens: [] };
};
