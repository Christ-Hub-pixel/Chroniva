/**
 * Chroniva — Configuration & Client Supabase (Phase 2)
 *
 * 1. Colle ta clé publique "anon" (Project Settings -> API -> anon public)
 *    dans SUPABASE_ANON_KEY ci-dessous.
 * 2. Ne colle JAMAIS la clé "service_role" dans le navigateur.
 */
window.CHRONIVA_SUPABASE_CONFIG = {
  url: "https://rlvjeyaykmxbauanmtro.supabase.co",
  anonKey: "" // <-- Colle ici ta clé publique anon Supabase
};

(function () {
  const cfg = window.CHRONIVA_SUPABASE_CONFIG;
  const savedAnon = localStorage.getItem("chroniva_supabase_anon_key") || "";
  const effectiveUrl = cfg.url;
  const effectiveKey = (cfg.anonKey && cfg.anonKey.trim()) || savedAnon.trim();

  let client = null;
  if (effectiveUrl && effectiveKey && window.supabase && typeof window.supabase.createClient === "function") {
    client = window.supabase.createClient(effectiveUrl, effectiveKey, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true
      }
    });
  }

  function todayIsoDate() {
    return new Date().toISOString().slice(0, 10);
  }

  window.ChronivaDB = {
    isConfigured() {
      return Boolean(client);
    },
    getClient() {
      return client;
    },
    saveAnonKey(key) {
      localStorage.setItem("chroniva_supabase_anon_key", (key || "").trim());
      window.location.reload();
    },

    // ---------------- AUTH ----------------
    async getSession() {
      if (!client) return null;
      const { data, error } = await client.auth.getSession();
      if (error) throw error;
      return data.session;
    },
    async signIn(email, password) {
      if (!client) throw new Error("Supabase non configuré");
      const { data, error } = await client.auth.signInWithPassword({ email, password });
      if (error) throw error;
      return data;
    },
    async signUp(email, password, fullName) {
      if (!client) throw new Error("Supabase non configuré");
      const { data, error } = await client.auth.signUp({
        email,
        password,
        options: { data: { full_name: fullName || "" } }
      });
      if (error) throw error;
      return data;
    },
    async signInWithGoogle() {
      if (!client) throw new Error("Supabase non configuré");
      const redirectTo = new URL("app.html", window.location.href).href;
      const { data, error } = await client.auth.signInWithOAuth({
        provider: "google",
        options: { redirectTo }
      });
      if (error) throw error;
      return data;
    },
    async resetPassword(email) {
      if (!client) throw new Error("Supabase non configuré");
      const { error } = await client.auth.resetPasswordForEmail(email);
      if (error) throw error;
    },
    async signOut() {
      if (!client) return;
      await client.auth.signOut();
    },

    // ---------------- LOAD ALL ----------------
    async loadWorkspace(userId) {
      if (!client) return null;
      const today = todayIsoDate();
      const [
        profileRes,
        tasksRes,
        subtasksRes,
        projectsRes,
        eventsRes,
        habitsRes,
        habitLogsRes,
        notesRes,
        sessionsRes,
        subsRes
      ] = await Promise.all([
        client.from("profiles").select("*").eq("id", userId).maybeSingle(),
        client.from("tasks").select("*").is("deleted_at", null).order("created_at", { ascending: false }),
        client.from("subtasks").select("*").is("deleted_at", null).order("sort_order", { ascending: true }),
        client.from("projects").select("*").is("deleted_at", null).order("created_at", { ascending: false }),
        client.from("events").select("*").is("deleted_at", null).order("starts_at", { ascending: true }),
        client.from("habits").select("*").is("deleted_at", null).order("created_at", { ascending: true }),
        client.from("habit_logs").select("*").eq("logged_date", today).is("deleted_at", null),
        client.from("notes").select("*").is("deleted_at", null).order("is_pinned", { ascending: false }).order("updated_at", { ascending: false }),
        client.from("time_sessions").select("*").gte("started_at", today + "T00:00:00Z").is("deleted_at", null),
        client.from("subscriptions").select("plan_code,status").eq("status", "active").limit(1)
      ]);

      const subtasksByTask = {};
      (subtasksRes.data || []).forEach((s) => {
        if (!subtasksByTask[s.task_id]) subtasksByTask[s.task_id] = [];
        subtasksByTask[s.task_id].push({ id: s.id, t: s.title, d: Boolean(s.is_done) });
      });

      const projectMap = {};
      (projectsRes.data || []).forEach((p) => { projectMap[p.id] = p.name; });

      const doneHabitsSet = new Set((habitLogsRes.data || []).filter((l) => l.completed).map((l) => l.habit_id));

      const focusSecondsToday = (sessionsRes.data || []).reduce((acc, s) => acc + (s.duration_seconds || 0), 0);
      const activePlanCode = (subsRes.data && subsRes.data[0]?.plan_code) || "free";
      const planLabels = {
        free: "Chroniva Free · 0 FCFA",
        plus: "Chroniva Plus · 2 000 FCFA/mois",
        pro: "Chroniva Pro · 4 000 FCFA/mois"
      };

      return {
        profile: profileRes.data || { full_name: "", email: "" },
        plan: planLabels[activePlanCode] || planLabels.free,
        focusMinutesToday: Math.round(focusSecondsToday / 60),
        projects: projectsRes.data || [],
        tasks: (tasksRes.data || []).map((t) => ({
          id: t.id,
          title: t.title,
          priority: t.priority || "normale",
          project: t.project_id && projectMap[t.project_id] ? "#" + projectMap[t.project_id] : "#Général",
          due: t.due_at ? new Date(t.due_at).toLocaleDateString("fr-FR") : "Aujourd'hui",
          overdue: t.status === "overdue",
          done: t.status === "done",
          subtasks: subtasksByTask[t.id] || []
        })),
        events: (eventsRes.data || []).map((e) => {
          const s = new Date(e.starts_at);
          const en = new Date(e.ends_at);
          return {
            id: e.id,
            title: e.title,
            day: s.toLocaleDateString("fr-FR", { weekday: "short", day: "numeric" }),
            start: s.toTimeString().slice(0, 5),
            end: en.toTimeString().slice(0, 5),
            cat: e.is_focus_block ? "Focus" : "Projet",
            conflict: false
          };
        }),
        habits: (habitsRes.data || []).map((h) => ({
          id: h.id,
          title: h.title,
          sched: h.reminder_time ? `${String(h.reminder_time).slice(0, 5)} · Tous les jours` : "Tous les jours",
          icon: h.icon_key || "bolt",
          streak: h.current_streak || 0,
          done: doneHabitsSet.has(h.id)
        })),
        notes: (notesRes.data || []).map((n) => ({
          id: n.id,
          title: n.title,
          content: n.content || "",
          project: n.project_id && projectMap[n.project_id] ? "#" + projectMap[n.project_id] : "#Général",
          updated: new Date(n.updated_at).toLocaleDateString("fr-FR"),
          pinned: Boolean(n.is_pinned)
        }))
      };
    },

    // ---------------- MUTATIONS ----------------
    async createTask(userId, title, priority) {
      if (!client) return null;
      const { data, error } = await client
        .from("tasks")
        .insert({ user_id: userId, title, priority, status: "todo" })
        .select()
        .single();
      if (error) throw error;
      return data;
    },
    async setTaskDone(taskId, done) {
      if (!client) return;
      const { error } = await client
        .from("tasks")
        .update({ status: done ? "done" : "todo", completed_at: done ? new Date().toISOString() : null })
        .eq("id", taskId);
      if (error) throw error;
    },
    async setSubtaskDone(subtaskId, done) {
      if (!client) return;
      const { error } = await client.from("subtasks").update({ is_done: done }).eq("id", subtaskId);
      if (error) throw error;
    },
    async createEvent(userId, title, startHHMM, endHHMM, cat) {
      if (!client) return null;
      const today = todayIsoDate();
      const startsAt = new Date(`${today}T${startHHMM}:00`);
      let endsAt = new Date(`${today}T${endHHMM}:00`);
      if (endsAt <= startsAt) endsAt = new Date(startsAt.getTime() + 60 * 60 * 1000);
      const { data, error } = await client
        .from("events")
        .insert({
          user_id: userId,
          title,
          starts_at: startsAt.toISOString(),
          ends_at: endsAt.toISOString(),
          is_focus_block: cat === "Focus"
        })
        .select()
        .single();
      if (error) throw error;
      return data;
    },
    async createProject(userId, name) {
      if (!client) return null;
      const { data, error } = await client
        .from("projects")
        .insert({ user_id: userId, name, status: "active" })
        .select()
        .single();
      if (error) throw error;
      return data;
    },
    async createHabit(userId, title) {
      if (!client) return null;
      const { data, error } = await client
        .from("habits")
        .insert({ user_id: userId, title, icon_key: "bolt" })
        .select()
        .single();
      if (error) throw error;
      return data;
    },
    async toggleHabitToday(userId, habitId, nowDone, newStreak) {
      if (!client) return;
      const today = todayIsoDate();
      await client.from("habit_logs").upsert(
        { user_id: userId, habit_id: habitId, logged_date: today, completed: nowDone },
        { onConflict: "habit_id,logged_date" }
      );
      await client.from("habits").update({ current_streak: Math.max(0, newStreak) }).eq("id", habitId);
    },
    async createNote(userId, title, content) {
      if (!client) return null;
      const { data, error } = await client
        .from("notes")
        .insert({ user_id: userId, title, content })
        .select()
        .single();
      if (error) throw error;
      return data;
    },
    async setNotePinned(noteId, pinned) {
      if (!client) return;
      await client.from("notes").update({ is_pinned: pinned }).eq("id", noteId);
    },
    async logFocusSession(userId, durationMinutes) {
      if (!client) return;
      const now = new Date();
      const started = new Date(now.getTime() - durationMinutes * 60 * 1000);
      await client.from("time_sessions").insert({
        user_id: userId,
        started_at: started.toISOString(),
        ended_at: now.toISOString(),
        duration_seconds: durationMinutes * 60,
        session_type: "pomodoro",
        status: "completed"
      });
    }
  };
})();
