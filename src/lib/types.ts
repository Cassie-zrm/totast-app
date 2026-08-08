export type Task = {
  id: string;
  user_id: string;
  title: string;
  notes: string | null;
  due_at: string | null;
  remind_at: string | null;
  repeat_rule: "none" | "daily";
  completed_at: string | null;
  created_at: string;
  updated_at: string;
  task_kind: "normal" | "money";
  amount_total: number;
  amount_received: number;
};

export type TaskPayment = {
  id: string;
  task_id: string;
  user_id: string;
  amount: number;
  received_at: string;
  created_at: string;
};
