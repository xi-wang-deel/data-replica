# int_product_recommendation_cycles

{% docs int_product_recommendation_cycles__unique_key %}
This is a unique md5 hash on cycle_number, organization_id, product
{% enddocs %}

{% docs int_product_recommendation_cycles__cycle_number %}
Cycle number of the recommendation
{% enddocs %}

{% docs int_product_recommendation_cycles__organization_id %}
Organization id
{% enddocs %}

{% docs int_product_recommendation_cycles__product %}
Product feature that is recommended
{% enddocs %}

{% docs int_product_recommendation_cycles__recommendation_count %}
Total days this product is recommended
{% enddocs %}

{% docs int_product_recommendation_cycles__first_recommendation_date %}
Date when the recommendation cycle started 
{% enddocs %}

{% docs int_product_recommendation_cycles__last_recommendation_date %}
Date when the recommendation cycle ended. Today's date is entered if the cycle still continues.
{% enddocs %}

{% docs int_product_recommendation_cycles__avg_recommendation_rank %}
Average recommendation rank of the feature per recommendation cycle
{% enddocs %}

{% docs int_product_recommendation_cycles__recommendation_channel %}
Recommendation channel used for this feature. Recommendation engine or Marketing Banner
{% enddocs %}

{% docs int_product_recommendation_cycles__impression_count %}
Count of impressions the given marketing banner got in the client dashboard.
{% enddocs %}

{% docs int_product_recommendation_cycles__click_count %}
Count of clicks the given marketing banner got in the client dashboard.
{% enddocs %}