export default function AuthLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <main className="mx-auto max-w-md px-4 py-12 sm:py-16">
      <div className="rounded-xl border border-border bg-surface p-6 sm:p-8">
        {children}
      </div>
    </main>
  );
}