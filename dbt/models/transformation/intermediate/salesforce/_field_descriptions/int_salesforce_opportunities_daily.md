# int_salesforce_opportunities_daily

{% docs int_salesforce_opportunities_daily__opportunity_date_id %}
Surrogate key for a combo of date + opportunity ID
{% enddocs %}

{% docs int_salesforce_opportunities_daily__opportunity_id %}
Identifier for an opportunity in Salesforce
{% enddocs %}

{% docs int_salesforce_opportunities_daily__opportunity_main_contact_id %}
The main contact associated with the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities_daily__opportunity_owner_id %}
The owner of the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities_daily__opportunity_sdr_owner_id %}
The sales development rep responsible for the opportunity
{% enddocs %}

{% docs int_salesforce_opportunities_daily__deal_room_status %}
External status of a quote sent out to a customer:
- DRAFT
- WON
- PUBLISHED
- OF SIGNED
{% enddocs %}

{% docs int_salesforce_opportunities_daily__stage_name %}
Status of opportunity on salesforce.

| Stage Name               | description                                                    |
|--------------------------|----------------------------------------------------------------|
| Closed Lost              | Opportunity is closed. Prospect is lost.                       |
| Closed Won               | Opportunity is closed. Sales process is done. Prospect is won. |
| Evaluation               | Prospect is evaluating the product.                            |
| Interest                 | Prospect is interested in Deel product.                        |
| Proposal \ Negotiation   | Pricing proposal is sent. Working on negotiation.              |
| Onboarding               | Prospect is on onboarding stage to Deel product.               |
| Mutual Agreement         | -                                                              |
| Unqualified              | Prospect is not qualified enough to proceed sales process.     |
| First Client to Deel     | It is first client to Deel.                                    |
{% enddocs %}

{% docs int_salesforce_opportunities_daily__partition_date %}
The date to get Salesforce object stats for
{% enddocs %}
