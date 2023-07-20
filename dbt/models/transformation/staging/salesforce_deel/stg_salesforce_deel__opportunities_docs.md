{% docs stg_salesforce_deel_opportunities__opportunity_id %}
Identifier for an opportunity in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_owner_id %}
The owner of the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__account_id %}
The Salesforce account associated with the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__main_contact_id %}
The main contact associated with the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__sdr_owner_email %}
The email address of the SDR responsible for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_name %}
The name of the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_type %}
One of:
- New Business
- Existing Business
- Expansion CSM
- Partner Referral
- Partnership Opportunity
- Alliance Opportunity
- Latam Partnership
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__stage_name %}
The current stage of the opp, typically one of:
- Closed Lost
- Closed Won
- Evaluation
- Sales Qualified
- Pre-Qualification
- Interest
- Proposal \ Negotiation
- Mutual Agreement
- Onboarding
- Unqualified
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__is_won %}
True if stage_name is 'Closed Won'
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__num_expected_ic %}
The number of ICs expected for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__num_expected_eor %}
The number of EORs expected for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__lost_reason %}
The reason the opportunity was lost
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__lost_sub_reason %}
More detailed reason of why the opportunity was lost
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_lead_source %}
The main lead source for the opportunity, based on unknown logic inside Salesforce 
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__forecasting_category %}
"Potential to Close" in Salesforce, possible values (if included):
- Pipeline
- Best Case
- Commit
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_created_at %}
The time of when the opportunity was created
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__first_demo_date %}
The date of the first demo being held for the opportunity
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__sales_qualified_date %}
The date of when the opportunity was converted into a Sales Qualified Stage
{% enddocs %}

{% docs stg_salesforce_deel_opportunities__opportunity_close_date %}
The date of when the opportunity was closed (with any outcome)
{% enddocs %}
