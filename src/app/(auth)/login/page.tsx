import type { Metadata } from "next";
import Link from "next/link";
import LoginForm from "@/components/forms/LoginForm";
import { getSafeRedirectPath, withNext } from "@/lib/redirect";

export const metadata: Metadata = { title: "Log in" };

type LoginPageProps = {
  searchParams: Promise<{ next?: string | string[] }>;
};

export default async function LoginPage({ searchParams }: LoginPageProps) {
  const { next } = await searchParams;
  const nextPath = getSafeRedirectPath(Array.isArray(next) ? next[0] : next);

  return (
    <>
      <h1 className="text-2xl font-bold tracking-tight">Log in</h1>
      <div className="mt-6">
        <LoginForm next={nextPath} />
      </div>
      <p className="mt-6 text-sm text-muted">
        New here?{" "}
        <Link
          href={withNext("/register", nextPath)}
          className="text-accent hover:text-accent-hover"
        >
          Create an account
        </Link>
      </p>
    </>
  );
}