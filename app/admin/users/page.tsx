import type { Metadata } from "next";
import { getAdminUsers } from "@/lib/data";
import AdminUsers from "@/components/admin/admin-users";

export const metadata: Metadata = { title: "مدیریت کاربران" };

export default async function AdminUsersPage() {
  const users = await getAdminUsers();
  return (
    <div>
      <h2 className="mb-5 text-lg font-extrabold text-coffee-950">
        کاربران{" "}
        <span className="text-sm font-normal text-coffee-400">
          ({users.length})
        </span>
      </h2>
      <AdminUsers users={users} />
    </div>
  );
}
