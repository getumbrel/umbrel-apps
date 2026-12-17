// https://pocketbase.io/docs/js-migrations/#creating-initial-superuser
// pb_migrations/1687801090_initial_superuser.js

migrate((app) => {
  let superusers = app.findCollectionByNameOrId("_superusers")

  let record = new Record(superusers)

  record.set("email", "umbrel@umbrel.local")
  // Older packages restoring data from a newer template lack the variable.
  record.set("password", $os.getenv("UMBREL_INITIAL_PASSWORD") || "umbrel-pocketbase")

  app.save(record)
}, (app) => { // optional revert operation
  try {
      let record = app.findAuthRecordByEmail("_superusers", "umbrel@umbrel.local")
      app.delete(record)
  } catch {
      // silent errors (probably already deleted)
  }
})
