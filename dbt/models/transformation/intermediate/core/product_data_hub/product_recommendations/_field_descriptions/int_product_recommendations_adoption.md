# int_product_recommendations_adoption

{% docs int_product_recommendations_adoption__unique_key %}
This is a unique md5 hash on cycle_number, organization_id, product, recommendation_channel
{% enddocs %}

{% docs int_product_recommendations_adoption__cycle_number %}
Cycle number of the recommendation. Consecutive no adoption recommendation cycles are merged with the cycle following with adoption.
{% enddocs %}

{% docs int_product_recommendations_adoption__organization_id %}
Organization id
{% enddocs %}

{% docs int_product_recommendations_adoption__product %}
Product feature that is recommended
{% enddocs %}

{% docs int_product_recommendations_adoption__recommendation_count %}
Total days this product is recommended during the given cycle.
{% enddocs %}

{% docs int_product_recommendations_adoption__first_recommendation_date %}
Date when the recommendation cycle started 
{% enddocs %}

{% docs int_product_recommendations_adoption__last_recommendation_date %}
Date when the recommendation cycle ended. Today's date is entered if the cycle still continues.
{% enddocs %}

{% docs int_product_recommendations_adoption__was_successfull %}
True if the recommendation cycle followed by an adoption.
{% enddocs %}

{% docs int_product_recommendations_adoption__adoption_date %}
Date of the adoption assoicated with the given recommendation cycle
{% enddocs %}

{% docs int_product_recommendations_adoption__avg_recommendation_rank %}
Average recommendation rank of the product per cycle
{% enddocs %}

{% docs int_product_recommendations_adoption__impression_count %}
Total count of impressions the given marketing banner got for the given recommendation cycle.
{% enddocs %}

{% docs int_product_recommendations_adoption__click_count %}
Total count of clicks the given marketing banner got for the given recommendation cycle.
{% enddocs %}

{% docs int_product_recommendations_adoption__total_revenue_in_usd %}
Total revenue in USD that is collected for this feature per each organization. The sum is calculated for the period between the date of adoption to current date for the 1st successfull adoption cycle.
{% enddocs %}