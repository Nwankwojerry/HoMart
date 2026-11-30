import Link from "next/link";

const departments = [
  "Groceries",
  "Home & Living",
  "Kitchen & Dining",
  "Home Appliances",
  "Electronics & Gadgets",
  "Personal Lifestyle",
  "Storage & Organisation",
  "Everyday Essentials",
];

export default function HomePage() {
  return (
    <main className="flex min-h-screen flex-col">
      <header className="border-b border-slate-200 bg-white">
        <div className="mx-auto flex max-w-7xl items-center justify-between px-5 py-5 sm:px-8">
          <Link aria-label="HoMart home" className="text-2xl font-bold tracking-tight text-brand-navy" href="/">
            Ho<span className="text-brand-teal">Mart</span>
          </Link>
          <nav aria-label="Main navigation" className="flex items-center gap-5 text-sm font-medium text-muted">
            <Link className="hover:text-brand-teal" href="#departments">Departments</Link>
            <Link className="hover:text-brand-teal" href="#about">About</Link>
          </nav>
        </div>
      </header>
      <section id="about" className="mx-auto flex w-full max-w-7xl flex-1 items-center px-5 py-20 sm:px-8">
        <div className="max-w-2xl">
          <p className="mb-4 text-sm font-semibold uppercase tracking-[0.18em] text-brand-teal">
            Everyday shopping, thoughtfully brought together
          </p>
          <h1 className="text-4xl font-bold leading-tight tracking-tight text-brand-navy sm:text-6xl">
            Home. Lifestyle. Gadgets. Everyday Essentials.
          </h1>
          <p className="mt-6 max-w-xl text-base leading-8 text-muted sm:text-lg">
            HoMart is building a convenient multi-category shopping experience for customers in Nigeria.
            The online store and connected in-store experience are being developed in stages.
          </p>
          <p className="mt-9 inline-flex rounded-lg bg-brand-teal px-5 py-3 text-sm font-semibold text-white">
            Store experience coming soon
          </p>
        </div>
      </section>
      <section id="departments" aria-labelledby="departments-title" className="bg-white py-14">
        <div className="mx-auto max-w-7xl px-5 sm:px-8">
          <h2 id="departments-title" className="text-2xl font-bold text-brand-navy">Explore our planned departments</h2>
          <p className="mt-2 text-muted">Our catalogue is being prepared. Department availability will be announced as the store develops.</p>
          <ul className="mt-7 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            {departments.map((department) => (
              <li key={department} className="rounded-xl border border-slate-200 p-4 font-medium text-brand-navy">
                {department}
              </li>
            ))}
          </ul>
        </div>
      </section>
      <footer className="border-t border-slate-200 bg-white">
        <div className="mx-auto max-w-7xl px-5 py-5 text-sm text-muted sm:px-8">
          HoMart · A project in development
        </div>
      </footer>
    </main>
  );
}
