# alert_email_template_spam_cooldown

{% docs alert_email_template_spam_cooldown__message %}
Formatted Slack message containing the spam alert details. This model combines both detection and cooldown logic:

**Detection Logic:**
- Monitors email templates over a 7-day rolling window
- Identifies templates where users receive >5 emails per day
- Calculates affected user counts per template

**Cooldown Logic:**
- Filters out templates that triggered alerts in the previous 6 days (days -2 to -7)
- Prevents alert spam by ensuring each template only alerts once per week

**Message Content:**
- Template name that exceeded the spam threshold
- Owner team responsible for the template
- Target audience for the template
- Number of affected users who received >5 emails per day

The message is formatted for direct posting to Slack channels and includes emojis and proper line breaks for readability.
{% enddocs %}
