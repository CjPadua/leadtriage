# Client brief: Elevate Coaching (demo scenario)

> **Fictional client.** Elevate Coaching is a demo scenario created for this portfolio project. All names, numbers and processes below are invented to make the system realistic.

## 1. The business

Elevate Coaching helps service-business owners (coaches, consultants, agencies, freelancers) grow from roughly $5k to $30k+ per month.

| Offer | Price | Format | Ideal buyer |
| --- | --- | --- | --- |
| Group program ("Elevate Circle") | $3,000 | 12 weeks, weekly group calls | Revenue $5k–$15k/mo, budget $3k–$5k |
| 1:1 coaching ("Elevate Private") | $10,000 | 6 months, private calls | Revenue $15k+/mo, budget $10k+ |

Team: the founder (coach), 1 sales rep who takes discovery calls, 1 virtual assistant.

## 2. The problem today

- About **300 applications a month** arrive from the website application form and a free lead magnet.
- The sales rep reads every application by hand and replies in **1 to 2 days**.
- There is **no consistent definition of a good lead**: two people reading the same application often disagree.
- Hot leads go cold or book with a competitor before anyone replies.
- Spam, students and "just browsing" applications eat into the rep's time.
- Nobody can answer "how many leads did we lose last month, and why?"

## 3. Goals (what success looks like)

| Goal | Target |
| --- | --- |
| Speed to a hot lead | Sales alerted in under **60 seconds** (p95) from form submit |
| Consistency | AI tier matches a human-labelled test set at least **85%** of the time; **0** hot leads labelled cold |
| No lost leads | Every application ends in a final state; failures are alerted and retryable |
| Cost | Under **$0.01** of AI cost per lead |
| Visibility | A dashboard showing leads, scores, reasons, and failures |

## 4. Out of scope (for this version)

- Automatically booking calls (the rep still books them).
- Sending AI-written emails to leads without human review.
- Payments, onboarding or anything after the sale.

## 5. The application form

These are the fields the intake workflow receives. Keys are what the form sends in its JSON payload.

| # | Question | Key | Type | Required | Options (value: label) |
| --- | --- | --- | --- | --- | --- |
| 1 | Full name | `name` | text | Yes | |
| 2 | Email | `email` | email | Yes | |
| 3 | Phone (optional) | `phone` | text | No | |
| 4 | What kind of business do you run? | `business_type` | single choice | Yes | `coach`: Coach · `consultant`: Consultant · `agency`: Agency · `freelancer`: Freelancer / service provider · `ecommerce`: E-commerce · `other`: Other |
| 5 | Current monthly revenue | `monthly_revenue` | single choice | Yes | `under_2k` · `2k_5k` · `5k_10k` · `10k_20k` · `20k_50k` · `50k_plus` |
| 6 | What's your main goal for the next 6 months? | `main_goal` | long text | Yes | |
| 7 | What's your biggest obstacle right now? | `biggest_obstacle` | long text | Yes | |
| 8 | How much are you ready to invest in reaching that goal? | `budget` | single choice | Yes | `under_1k` · `1k_3k` · `3k_5k` · `5k_10k` · `10k_plus` |
| 9 | When would you like to start? | `timeline` | single choice | Yes | `this_month` · `1_3_months` · `3_6_months` · `just_researching` |
| 10 | How did you hear about us? | `referral_source` | single choice | No | `instagram` · `youtube` · `podcast` · `referral` · `google` · `other` |

Example payload:

```json
{
  "form_id": "elevate-application-v1",
  "submitted_at": "2026-12-17T12:00:00+08:00",
  "name": "Maria Santos",
  "email": "maria@example.com",
  "phone": "",
  "business_type": "coach",
  "monthly_revenue": "10k_20k",
  "main_goal": "Grow from $12k to $25k a month by launching a group program.",
  "biggest_obstacle": "I'm fully booked 1:1 and can't take more clients.",
  "budget": "5k_10k",
  "timeline": "this_month",
  "referral_source": "podcast"
}
```

## 6. How the client defines a good lead

| Tier | Meaning | What happens |
| --- | --- | --- |
| Hot | Strong fit and ready now | Slack `#hot-leads` alert, CRM contact + "Book call" task within 60 s |
| Warm | Good fit, not ready yet | CRM contact, added to the nurture sequence |
| Cold | Weak fit (low budget, wrong business, no urgency) | Tagged in CRM, no follow-up |
| Disqualified | Spam, students, budget stated as zero, nonsense answers | Parked, no CRM contact |

The scoring rubric itself lives in `lib/prompts/` and is versioned.

## 7. People and channels

| Who | Needs | Channel |
| --- | --- | --- |
| Sales rep | Hot leads immediately, with the reasons | Slack `#hot-leads`, GHL task |
| Founder | Weekly picture of lead volume and quality | Dashboard |
| Operator (us) | Every failure, with a link to evidence | Slack `#ops-alerts`, dashboard failed runs |

## 8. Constraints

- **CRM:** GoHighLevel (the client already uses it).
- **Privacy:** contact details (email, phone) are never sent to the AI model; only the answers needed for scoring.
- **Reliability:** a CRM, Slack or AI outage must never lose a lead.
- **Time zone:** the client operates in Asia/Singapore (UTC+8); all timestamps are stored as `timestamptz`.
