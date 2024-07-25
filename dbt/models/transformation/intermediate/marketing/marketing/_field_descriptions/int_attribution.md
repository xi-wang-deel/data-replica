{% docs deel_marketing_int_attribution__unique_key %}
Surrogate key of touchpoint_id and opportunity_id, unque identifier for our attribution model
{% enddocs %}


{% docs deel_marketing_int_attribution__prospect_fifty_fifty_multiplier %}
0.5 for the first touch-point, and the last before reaching Marketing Qualified/Closed Won, 0.0 for all others
{% enddocs %}

{% docs deel_marketing_int_attribution__prospect_multiplier %}
Multiplier to be applied to prospect level conversions. We use a position decay attribution model:
- (1.0 * # touch-points) / touch-point rank position descending. First touch is doubled in weight
- Further documentation: https://support.innertrends.com/article/53-position-decay-attribution-model
{% enddocs %}

{% docs deel_marketing_int_attribution__opportunity_fifty_fifty_multiplier %}
0.5 for the first touch-point, and the last before reaching Marketing Qualified/Closed Won, 0.0 for all others
{% enddocs %}

{% docs deel_marketing_int_attribution__opportunity_multiplier %}
Multiplier to be applied to opportunity level conversions. We use a position decay attribution model:
- (1.0 * # touch-points) / touch-point rank position descending. First touch is doubled in weight
- Further documentation: https://support.innertrends.com/article/53-position-decay-attribution-model
{% enddocs %}

{% docs deel_marketing_int_attribution__days_since_last_touch %}
Number of days since the user's last touchpoint
{% enddocs %}
