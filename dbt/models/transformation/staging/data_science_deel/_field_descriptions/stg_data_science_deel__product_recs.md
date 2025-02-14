# stg_data_science_deel__product_recs

{% docs stg_data_science_deel__product_recs__unique_key %}
Unique identifier created from organization_id, product code and saved_at
{% enddocs %}

{% docs stg_data_science_deel__product_recs__organization_id %}
Organization unique identifier
{% enddocs %}

{% docs stg_data_science_deel__product_recs__product %}
Feature name as per analytics.core.dim_product_features
{% enddocs %}

{% docs stg_data_science_deel__product_recs__adoption_status %}
Adopted, early_adoption or no_adoption
{% enddocs %}

{% docs stg_data_science_deel__product_recs__ownership %}
Csm or sales
{% enddocs %}

{% docs stg_data_science_deel__product_recs__explanation %}
String explaining the recommendation score
{% enddocs %}

{% docs stg_data_science_deel__product_recs__recommendation_score %}
Score between 0 and 1, that takes into account both popularity_score and the recency_boost_factor.
{% enddocs %}

{% docs stg_data_science_deel__product_recs__saved_at %}
Date recommendations generated
{% enddocs %}

{% docs stg_data_science_deel__product_recs__popularity_score %}
Score between 0 and 1, indicating how popular given product is among other similar organizations.
{% enddocs %}

{% docs stg_data_science_deel__product_recs__days_since_available %}
Max first adoption date of a given product or feature.
{% enddocs %}

{% docs stg_data_science_deel__product_recs__recency_boost_factor %}
A score between 0 and 0.7 based on days_since_available that increases the recommendation score. More recently added products get a higher boost.
{% enddocs %}