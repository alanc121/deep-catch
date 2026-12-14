// Supabase connection for Deep catch.
// The "anon"/"publishable" key is meant to be public: row-level security in
// supabase/schema.sql is what protects the data. Never put the service_role key here.
window.DEEPCATCH = {
  url: "https://YOUR-PROJECT.supabase.co",
  key: "YOUR-ANON-KEY"
};
