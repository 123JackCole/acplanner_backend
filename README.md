AC Planner
========================

AC Planner is a site aimed at Animal Crossing New Horizons enthusiasts!

Here's a video [demo](https://www.youtube.com/watch?v=lEGqJHjB6ck)

This repo contains the files for setting up the database for AC Planner. To effectively use this project for your personal user you will need an API key from [Nookipedia](https://nookipedia.com/api/).

---

## Installation

You need [Ruby 3.4](https://www.ruby-lang.org/en/downloads/) and [Postgres](https://www.postgresql.org/download/).

1. Clone the repository and go into its folder
2. Run `bundle install`
3. Start Postgres
4. Run `ruby bin/rails db:create db:migrate`
5. Set `API_KEY` to your Nookipedia API key: `export API_KEY=...`, or `$env:API_KEY = "..."` in PowerShell
6. Run `ruby bin/rails db:seed`. It takes some time, and it deletes the accounts and lists already in the database
7. Set up the [frontend](https://github.com/123JackCole/acplanner_frontend)

If Postgres needs a user name or password, set `PGUSER` and `PGPASSWORD`.

---

## Starting the Application

1. Start Postgres
2. Run `ruby bin/rails server` to start the backend on port 3000
3. Run `npm start` in the frontend

---

## Tests

`ruby bin/rails db:test:prepare test`

Leave `DATABASE_URL` unset when you run them: the tests empty whatever database it points to.

---

## Running it on a server

| Variable | What it is |
|---|---|
| `RAILS_ENV` | `production` |
| `SECRET_KEY_BASE` | Signs the login tokens. Make one with `ruby bin/rails secret` and keep it private |
| `DATABASE_URL` | Address of the Postgres database |
| `FRONTEND_ORIGINS` | Websites that may call the API, separated by commas. Default: `https://123jackcole.github.io` |

`/up` answers 200 when the app is running.

---

## Technology Used

Ruby, 
ActiveRecord,
Rails,
Postgres,
Javascript,
React

---

## Contributing

This project gets its information from the [Nookipedia API](https://nookipedia.com/api/)

---

## Author

Jack Cole - [GitHub](https://github.com/123JackCole)

---

## License

This project is licensed under [MIT](https://en.wikipedia.org/wiki/MIT_License#References)

Copyright (c) <2020> <Jack Cole>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
