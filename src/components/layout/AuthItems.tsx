import Link from "next/link";
import { signOut } from "@/app/(auth)/actions";
import { createClient } from "@/lib/supabase/server";

export default async function AuthItems() {
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();

  if (!data?.claims) {
    return (
      <li>
        <Link href="/login" className="hover:text-foreground">
          Log in
        </Link>
      </li>
    );
  }

  return (
    <>
      <li>
        <Link href="/orders" className="hover:text-foreground">
          Orders
        </Link>
      </li>
      <li>
        <form action={signOut}>
          <button type="submit" className="hover:text-foreground">
            Log out
          </button>
        </form>
      </li>
    </>
  );
}