{% macro calculate_csat_score(ratings) %}
div0(count_if({{ ratings }} in (4,5)), count(*))*100 
{% endmacro %}