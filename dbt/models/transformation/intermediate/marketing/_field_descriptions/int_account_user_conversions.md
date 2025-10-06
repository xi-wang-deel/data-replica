# int_account_user_conversions

{% docs int_account_user_conversions__unique_key %}
Surrogate key of account_user_id + marketing_qualified_at (the latter can be null)
{% enddocs %}

{% docs int_account_user_conversions__first_sales_activity_at %}
The first timestamp where the prospect had an activity owned by an SDR (only activities within 90 days of MQL date being considered)
{% enddocs %}

{% docs int_account_user_conversions__first_first_demo_booked_at %}
Timestamp when the first demo with our sales team was booked (only activities within 90 days of MQL date being considered)
{% enddocs %}

{% docs int_account_user_conversions__first_first_demo_occurred_at %}
Timestamp when the prospect first had a demo with our sales team (only activities within 90 days of MQL date being considered)
{% enddocs %}

{% docs int_account_user_conversions__sales_qualified_date %}
The first date when an opportunity connected to the prospect was sales qualified (only SQOs within 90 days of MQL date being considered)
{% enddocs %}

{% docs int_account_user_conversions__opportunity_won_date %}
The first date when an opportunity connected to the prospect was won (only opportunities SQO'd within 90 days of MQL date being considered)
{% enddocs %}

{% docs int_account_user_conversions__unqualified_at %}
The first date when an prospect is marked as Unqualified by the sales team after being marketing qualified)
{% enddocs %}

{% docs int_account_user_conversions__nurtured_at %}
The first date when an prospect is marked as Nurture by the sales team after being marketing qualified)
{% enddocs %}

{% docs int_account_user_conversions__sales_qualified_marketing_direct_date %}
The first date when an opportunity connected to the prospect was sales qualified by the Marketing Horseman (only SQOs within 90 days of MQL date being considered)
{% enddocs %}

{% docs int_account_user_conversions__is_unrouted %}
True if the Contact/Lead is not currently owned by anyone or by a system user (SFDC Admin or Frank Owner )
{% enddocs %}

{% docs int_account_user_conversions__first_activity_owner_id %}
User ID of the Deel employee who owns the first activity after MQL
{% enddocs %}

{% docs int_account_user_conversions__rejected_at %}
The first time the prospect was unqualified or nurtured, without having any activity with our sales team
{% enddocs %}

{% docs int_account_user_conversions__has_correct_routing_sub_region %}
True if the prospect has been routed to a user in the same sub-region as their enriched country
{% enddocs %}

{% docs int_account_user_conversions__has_correct_routing_product %}
True if the prospect has been routed to a user specializing in the same product as MQL Product Category (or Deel Core for the general category)
{% enddocs %}

{% docs int_account_user_conversions__has_correct_routing_role %}
True if the prospect has been routed to the correct role; AE for demo requests, SDRs for non-demos or product specific demos, GWC or GWC SDRs for existing business
{% enddocs %}

{% docs int_account_user_conversions__has_correct_routing %}
True if the prospect has been routed to the correct role and correct product
{% enddocs %}

{% docs int_account_user_conversions__activities %}
Number of activities by our sales team connected to an MQL within 90 days
{% enddocs %}
