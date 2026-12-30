# Job Radar

**A self-hosted n8n automation that finds data and AI internships, scores them, and sends the best ones to Telegram every morning.**

It runs on your own computer with Docker. It costs nothing, and the AI model that reads your job alert emails is local, so your emails stay on your machine.

![n8n](https://img.shields.io/badge/n8n-2.49-EA4B71?logo=n8n&logoColor=white)
![Docker Compose](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Ollama](https://img.shields.io/badge/Ollama-qwen2.5%3A3b-333333)
![Telegram](https://img.shields.io/badge/Telegram-Bot%20API-26A5E4?logo=telegram&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-Code%20nodes-F7DF1E?logo=javascript&logoColor=black)

![Offers page with scores, filters and buttons](docs/images/offers-page.png)

## What it does

- **Collects** offers every 6 hours from public sources, and from the job alert emails you already receive.
- **Reads emails with a local LLM.** A small model turns each alert email into structured data: title, company, place, duration, skills and link.
- **Scores** each offer from 0 to 100 with clear rules, and shows the reasons next to the score.
- **Sends** the 5 best new internships to Telegram each morning, with **I applied** and **Skip** buttons.
- **Reminds** you to follow up 7 days after you applied.
- **Shows** everything on one page, with filters by country, type and date, and a CSV export.

A Telegram message looks like this:

```
80/100 · Data Engineer Intern
Published today
Royal Bank of Canada · Toronto, ON, Canada

data engineering role · internship · good location

[ Open offer ]
[ I applied ]  [ Skip ]
```

## How it works

```mermaid
flowchart LR
    A[Arbeitnow API] --> C[Clean]
    B[SimplifyJobs lists] --> C
    M[Job alert emails] --> L[Local LLM<br/>Ollama, qwen2.5:3b]
    L --> C
    C --> S[Score 0 to 100]
    S --> D[(n8n data tables)]
    D --> P[Offers page]
    D --> T[Telegram bot]
    P -- status --> D
    T -- buttons --> D
```

| Workflow | Role |
|---|---|
| `1 - Score and save offers` | Gives the score, removes duplicates and saves |
| `2 - Search public job boards` | Collects offers every 6 hours, or when you click **Search now** |
| `3 - Read job alert emails` | Reads one mailbox folder and extracts the offers with the local model |
| `4 - Offers page` | The web page, its buttons and the CSV export |
| `5 - Telegram messages and buttons` | The bot: morning message, buttons and reminders |
| `6 - Test the AI` | Runs the email step on a sample email and saves nothing |

![Telegram workflow in n8n](docs/images/workflow-telegram.png)

<details>
<summary><b>More screenshots of the workflows</b></summary>

![Search workflow](docs/images/workflow-search.png)
![Scoring workflow](docs/images/workflow-score.png)
![Email workflow](docs/images/workflow-emails.png)
</details>

## Design choices

- **AI only where it is needed.** Emails have no fixed format, so a language model reads them. The score uses rules, so it is stable and easy to explain.
- **It keeps working without the AI.** If the model does not answer, the links of the email are used instead.
- **One source can fail.** The others still run.
- **The bot has one owner.** The first person who writes to it becomes the owner, and every other chat is ignored.
- **Local only.** n8n listens on `127.0.0.1`, so the page is not open to your network.

## Quick start

You need [Docker Desktop](https://www.docker.com/products/docker-desktop/) and about 10 GB of free disk space.

```bash
git clone https://github.com/farahktb/job-radar.git
cd job-radar
docker compose up -d
```

The first start downloads n8n, Ollama and the model (about 2 GB for the model). Then open **http://localhost:5678/webhook/offers** and click **Search now**. The first offers appear after about a minute.

To open the workflows, go to http://localhost:5678 and create your local n8n account.

### Add Telegram (optional)

1. In Telegram, open **@BotFather**, send `/newbot` and copy the token.
2. Copy `.env.example` to `.env` and paste the token.
3. Run `docker compose up -d` again, then write any message to your bot.

### Add your job alert emails (optional)

1. In Gmail, create a filter that puts your job alerts in a label named **Job alerts**.
2. In n8n, open **3 - Read job alert emails** and add an IMAP credential: `imap.gmail.com`, port `993`, SSL on, your address and a Google app password.
3. Click **Publish**. It reads only that label and changes nothing in your mailbox.

To check the model first, open http://localhost:5678/webhook/test-ai.

## Make it yours

| To change | Open |
|---|---|
| Roles, skills, places, minimum score | `1 - Score and save offers`, step **Score offers** |
| Time of the morning message | `5 - Telegram messages and buttons`, step **Read updates** |
| Sources | `2 - Search public job boards` |

The default settings look for data and AI internships that start around February, in Morocco, France, Canada and the USA.

## Limits

- Most of the offers from the public lists are in Canada and the USA. For Morocco and France, the email alerts are the best source.
- A small local model can misread an email. Open the offer to check the details before you apply.
- It never applies for you. You read each offer and decide.

## Project structure

```
├── workflows/           the six n8n workflows
├── docs/images/         screenshots
├── docker-compose.yml   n8n, Ollama and the model
├── setup.sh             installs the workflows on the first start
└── .env.example         where the Telegram token goes
```

## Data sources

[Arbeitnow job board API](https://www.arbeitnow.com/api/job-board-api) and the public internship and new graduate lists by [SimplifyJobs](https://github.com/SimplifyJobs).

## Author

Farah Khattabi, engineering student in Data Science and IoT · [Portfolio](https://khattabi-farah.vercel.app) · [LinkedIn](https://www.linkedin.com/in/farah-khattabi/)
