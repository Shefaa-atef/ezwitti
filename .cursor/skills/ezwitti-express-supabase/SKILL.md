---
name: ezwitti-express-supabase
description: Extends the Ezwitti Node.js and Express backend. Use for API modules, account roles, meal sponsorship or redemption, QR codes, and Supabase migrations.
---

# Ezwitti Express and Supabase

1. Locate the owning module under backend_&_ai/src/modules. Keep request parsing and response formatting at the Express boundary, with business logic in the module.
2. Validate inputs and enforce role and resource ownership before mutation. Keep Supabase client construction in src/integrations/supabase and credentials in environment variables.
3. Put table, database function, and row-level security changes in SQL migrations under supabase/migrations.
4. For redemption, verify the code, restaurant, available inventory, and usage limit. Consume the code and update inventory in a single database transaction so a retry cannot redeem twice. Sponsorship confirmation follows the restaurant's receipt of payment outside the app.
5. Start the backend with npm start and check /health. For a changed endpoint, exercise the relevant account roles and failure cases.

For example, the redemption module owns completing a claim. The QR module can supply token-validation logic while the database transaction applies the redemption and inventory update together.
