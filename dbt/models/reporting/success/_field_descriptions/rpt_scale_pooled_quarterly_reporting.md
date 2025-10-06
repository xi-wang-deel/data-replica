# rpt_scale_pooled_quarterly_reporting

{% docs rpt_scale_pooled_quarterly_reporting__unique_key %}
Unique key of the model, consisting of Organization ID & Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__base_csm_client_segment %}
Organization CSM segment at the Locking Date.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__base_csm_client_segment_3m %}
Organization CSM segment 3 months before the Locking Date.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__scale_movement %}
Framework used to determine how a client that was Scale pooled at Locking Date is behaving during the quarter:
* Graduated: organization hasn't churned and moved to a higher CSM segment
* Expanded: organization hasn't churned, remained within Scale and increased ARR by more than 10%
* Retained: organization hasn't churned, remained within Scale and maintained ARR (10% or less variation)
* Contracted: organization hasn't churned, remained within Scale and decreased ARR by more than 10%
* Churned: organization has churned and was already in Scale 3 months before the Locking Date
* Churned (after contracting-in): organization has churned and wasn't in Scale 3 months before the Locking Date
* Other: organization doesn't fit into any of the other definitions
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__scale_movement_simplified %}
Simplified framework used to determine how a client that was Scale pooled at Locking Date is behaving during the quarter:
* Upwards: organization hasn't churned and has increased ARR by more than 10% and/or moved to a higher CSM segment
* Flat: organization hasn't churned and has maintained ARR (10% or less variation)
* Downwards: organization has churned and/or reduced ARR by more than 10%
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__churn_main_reason_current %}
Latest Churn Main Reason attributed to the organization.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__base_arr_usd %}
Organization's ARR at Locking Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__arr_usd %}
Organization's ARR at Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_csqls_generated_in_quarter %}
Volume of Customer Success Qualified Leads (CSQLs) generated for the organization in the Reporting Quarter.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_emails_sent_in_quarter_rolling %}
Rolling volume of emails sent to the organization since the beginning of the Reporting Quarter until (and including) the Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_emails_sent_3m_rolling %}
Rolling volume of emails sent to the organization over the last 3 months (including the Reporting Month).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_emails_opened_in_quarter_rolling %}
Rolling volume of emails opened by the organization since the beginning of the Reporting Quarter until (and including) the Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_emails_opened_3m_rolling %}
Rolling volume of emails opened by the organization over the last 3 months (including the Reporting Month).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_emails_clicked_in_quarter_rolling %}
Rolling volume of emails clicked by the organization since the beginning of the Reporting Quarter until (and including) the Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_emails_clicked_3m_rolling %}
Rolling volume of emails clicked by the organization over the last 3 months (including the Reporting Month).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_norah_tickets_in_quarter_rolling %}
Rolling volume of Zendesk tickets deflected by the AI (Norah) since the beginning of the Reporting Quarter until (and including) the Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_norah_tickets_3m_rolling %}
Rolling volume of Zendesk tickets deflected by the AI (Norah) over the last 3 months (including the Reporting Month).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_ai_conversations_in_quarter_rolling %}
Rolling volume of conversations with Deel AI since the beginning of the Reporting Quarter until (and including) the Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__count_ai_conversations_3m_rolling %}
Rolling volume of conversations with Deel AI over the last 3 months (including the Reporting Month).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__was_scale_pooled_eolq %}
Flag indicating if the organization was in the Scale Pooled segment at the end of the previous quarter.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__is_at_risk %}
Flag indicating if the organization hasn't churned, but has no ARR in the Reporting Month (organization is at risk of churning).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__is_churned %}
Flag indicating if the organization is churned as of the Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__is_churning %}
Flag indicating if the organization is churning in the Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__is_churned_in_start_month %}
Flag indicating if the organization has churned in the 1st month of the Reporting Quarter.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__had_no_arr_since_locking_month %}
Flag indicating if the organization had no ARR at Locking Month nor at Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__has_contracted_in %}
Flag indicating if the organization wasn't in Scale 3 months before the Locking Date (contracted-in).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__has_graduated %}
Flag indicating if the organization hasn't churned and moved to a higher CSM segment.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__is_new_client_in_scale %}
Flag indicating if the organization is new (Organization ID was null or hadn't recorded any SaaS revenue ever as of the end of the previous quarter) and is currently in Scale.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__has_churn_main_reason %}
Flag indicating if the organization has a churn main reason (only possible if Has Churned).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__has_digital_engagement_in_quarter_rolling %}
Flag indicating if the organization has had digital engagement since the beginning of the Reporting Quarter until (and including) the Reporting Month.
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__has_digital_engagement_3m_rolling %}
Flag indicating if the organization has had digital engagement over the last 3 months (including the Reporting Month).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__locking_date %}
Last day in the previous quarter (as compared to Reporting Quarter).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__locking_month %}
Last month in the previous quarter (as compared to Reporting Quarter).
{% enddocs %}

{% docs rpt_scale_pooled_quarterly_reporting__reporting_month %}
Month reflected in the data.
{% enddocs %}