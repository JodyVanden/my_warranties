# Plan: My Warranties — Ruby on Rails App

A multi-user warranty tracker built with Rails 8. Users belong to shared **households**, allowing families to collectively manage items and warranties. The app uses Rails 8's authentication generator, Active Storage for receipt uploads, Solid Queue for email reminder jobs, and Hotwire (Turbo + Stimulus) for dynamic search — all within the Rails default stack, zero extra auth or queue dependencies.

## Development Approach

This application will be built using **TDD (Test-Driven Development)** and **BDD (Behavior-Driven Development)** with:
- **RSpec** for unit and integration tests
- **Capybara** for feature/acceptance tests
- **FactoryBot** for test data
- **Shoulda Matchers** for model validations

## Steps

1. **Scaffold the Rails 8 app** with PostgreSQL, Hotwire, Active Storage, and Solid Queue enabled (`rails new my_warranties --database=postgresql`), then run `rails generate authentication` for the session-based auth system.

2. **Design the data models** in [db/schema.rb](db/schema.rb):
   - `User` — email, name, password_digest (from auth generator), belongs to `Household`, `invited_by_user_id` (optional, tracks who invited them)
   - `Household` — name (e.g. "The Smith Family"), `invite_token` (indexed, unique), `invite_token_expires_at`, `reminder_thresholds` (JSONB, stores custom reminder days like [30, 7, 1]); has many `Users` and `Items`
   - `Item` — name, category (string: "Electronics", "Appliances", "Tools", etc.), manufacturer, price (decimal), purchase_date, warranty_expires_on, warranty_duration_months (optional, for auto-calculation), store/retailer, serial_number (optional), is_archived (boolean, default false), notes; belongs to `Household`; has one Active Storage attachment (image or PDF receipt)
   - `WarrantyNotification` — tracks sent reminders per item/user to prevent duplicate emails

3. **Build household membership** with secure invite system:
   - On sign-up, user can create a new household or join via invite token
   - Household invite tokens are unique, indexed, and expire after 7 days
   - Generate shareable invite URL: `/households/join?token=abc123`
   - Track who invited whom via `invited_by_user_id` on User
   - Email invitation link to invitee

4. **Create Items CRUD** with Active Storage upload field:
   - Accept only: `image/jpeg`, `image/png`, `image/gif`, `application/pdf`
   - Max file size: 10MB (with compression for images if needed)
   - File type and size validations on the model
   - Display thumbnail preview for images and PDF icon for documents on show/index pages
   - Implement image compression using ImageProcessing gem if file exceeds threshold

5. **Implement the dynamic search bar** using a Turbo Frame wrapping the items list and a Stimulus controller:
   - Filter items by: name, manufacturer, category, store, serial number
   - Add warranty status filters: "expiring soon", "expired", "active"
   - Add date range filtering for purchase dates
   - No full page reload, search-as-you-type experience

6. **Set up warranty expiry email notifications** via recurring `WarrantyReminderJob` backed by **Solid Queue**:
   - Job runs daily, finds items expiring based on household's custom reminder thresholds (defaults: 30, 7, 1 days)
   - Send reminders through Action Mailer
   - Allow users to customize reminder thresholds per household
   - Implement "snooze" feature for dismissed reminders
   - Track sent notifications in `WarrantyNotification` to prevent duplicates

## Testing Strategy

All features will be developed test-first:

1. **Model tests** (RSpec + Shoulda Matchers):
   - Validations (presence, uniqueness, format)
   - Associations (belongs_to, has_many)
   - Custom methods and scopes
   - Active Storage attachments

2. **Controller tests** (RSpec):
   - Authentication and authorization
   - CRUD operations
   - Proper redirects and error handling

3. **Feature tests** (Capybara):
   - User sign-up and sign-in flows
   - Household creation and invitation
   - Item creation with file uploads
   - Dynamic search functionality
   - Email notifications (using ActionMailer::TestHelper)

4. **Job tests** (RSpec):
   - `WarrantyReminderJob` execution
   - Correct email delivery timing

## Further Considerations (Future Releases)

1. **Authorization layer** — implement Pundit to ensure users can only access their household's data; test authorization rules thoroughly.

2. **Audit trail** — add `created_by_user_id` and `updated_by_user_id` to Item model to track who made changes; useful for household accountability.

3. **Dashboard/Stats page** — show household summary:
   - Items expiring in next 30 days
   - Total warranty value (sum of all active item prices)
   - Category breakdown
   - Recently added items

4. **Export functionality** — CSV export of all household items for backup or insurance documentation purposes.

5. **Deployment** — when ready, the stack (PostgreSQL + Solid Queue) fits well on **Fly.io**, **Render**, or a VPS:
   - Use S3-compatible object storage (AWS S3, Cloudflare R2, or Backblaze B2) for Active Storage in production
   - Set up database migration strategy (e.g., run migrations before deployment)
   - Configure environment variables using Rails encrypted credentials (`rails credentials:edit`)
   - Add error monitoring (Sentry, Rollbar, or Honeybadger)
   - Set up automated backups for PostgreSQL database
