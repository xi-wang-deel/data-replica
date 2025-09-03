# fact_digest_templates_daily

{% docs fact_digest_templates_daily__template_name %}
The name of the digest email template
{% enddocs %}

{% docs fact_digest_templates_daily__digested_notifications %}
Number of notifications that were consolidated into this template's digest email
{% enddocs %}

{% docs fact_digest_templates_daily__emails_saved_attributed %}
Number of emails saved by using this template's digest, proportionally attributed based on the template's share of notifications within each email
{% enddocs %}

{% docs fact_digest_templates_daily__daily_total_counterfactual_emails_digest %}
Total number of individual emails that would have been sent (digest-eligible only)
{% enddocs %}

{% docs fact_digest_templates_daily__daily_total_digest_emails_sent %}
Total number of digest emails actually sent for the day
{% enddocs %}

{% docs fact_digest_templates_daily__daily_total_emails_saved %}
Total number of emails saved through digest consolidation for the day
{% enddocs %}

{% docs fact_digest_templates_daily__overall_total_non_digest_emails_sent %}
Number of non-digest emails sent on the given day
{% enddocs %}

{% docs fact_digest_templates_daily__overall_total_counterfactual_emails %}
Total emails that would have been sent without digest (non-digest + digest counterfactual)
{% enddocs %}

{% docs fact_digest_templates_daily__overall_total_actual_emails %}
Total emails actually sent (non-digest + digest emails sent)
{% enddocs %}
