{% docs deel_marketing_int_attribution_opportunities__qualified_meeting %}
1 if the opportunity has had a qualified meeting, 0 if not
{% enddocs %}

{% docs deel_marketing_int_attribution_opportunities__sales_qualified %}
1 if the opportunity has become sales qualified, 0 if not
{% enddocs %}

{% docs deel_marketing_int_attribution_opportunities__closed_won %}
1 if the opportunity was closed won, 0 if lost or still open
{% enddocs %}

{% docs int_salesforce_opportunities_attribution__unique_key %}
Surrogate key of touchpoint_id, opportunity_id; the grain of the int_salesforce_opportunities_attribution, as touchpoint data
gets repeated for prospects with multiple opportunities
{% enddocs %}
