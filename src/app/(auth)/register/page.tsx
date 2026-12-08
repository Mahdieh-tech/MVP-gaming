import type { Metadata } from "next";
import Link from "next/link";
import RegisterForm from "@/components/forms/RegisterForm";
import { getSafeRedirectPath, withNext } from "@/lib/redirect";

export const metadata: Metadata = { title: "Create account" };

type RegisterPageProps = {
  searchParams: Promise<{ next?: string | string[] }>;
};

export default async function RegisterPage({ searchParams }: RegisterPageProps) {
  const { next } = await searchParams;
  const nextPath = getSafeRedirectPath(Array.isArray(next) ? next[0] : next);

  return (
    <>
      <h1 className="text-2xl font-bold tracking-tight">Create account</h1>
      <div className="mt-6">
        <RegisterForm next={nextPath} />
      </div>
      <p className="mt-6 text-sm text-muted">
        Already have an account?{" "}
        <Link
          href={withNext("/login", nextPath)}
          className="text-accent hover:text-accent-hover"
        >
          Log in
        </Link>
      </p>
    </>
  );
}