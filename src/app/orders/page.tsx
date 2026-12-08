import type { Metadata } from "next";

export const metadata: Metadata = { title: "Orders" };

export default function OrdersPage() {
  return (
    <main className="mx-auto max-w-7xl px-4 py-10 sm:px-8">
      <h1 className="text-3xl font-bold tracking-tight">Your orders</h1>
      <p className="mt-2 text-muted">
        Your order history will appear here once checkout is built.
      </p>
    </main>
  );
}