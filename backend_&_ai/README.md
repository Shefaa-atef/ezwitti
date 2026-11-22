# Express backend

Use Node.js 22 or newer. Run these commands from this directory.

```powershell
npm ci
npm start
```

In another terminal, run the health check.

```powershell
Invoke-RestMethod http://localhost:3000/health
```

The endpoint returns a status of ok and can run without Supabase credentials. For future database calls, copy [.env.example](.env.example) to .env and set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY. The Supabase client factory initializes when called and currently has no product route calling it.

| Path | Responsibility |
| --- | --- |
| src/server.js | Read the port and start the server |
| src/app.js | Assemble the Express app and serve /health |
| src/config/ and src/middleware/ | Reserved for shared configuration and Express middleware |
| src/integrations/supabase/ | Supabase client factory |
| src/modules/ | Reserved for auth, accounts, restaurants, meal sponsorships, inventory, redemptions, history, QR codes, and redemption limits |
| supabase/migrations/ | Reserved for schema and policy migrations |
| hackathon/src/modules/ai_assistant/ | Reserved for the demo assistant and its project knowledge base |

The planned meal flows record restaurant-confirmed sponsorships and complete redemptions by validating single-use codes. Payment takes place directly between the sponsor and the restaurant.
