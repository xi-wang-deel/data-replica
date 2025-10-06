-- macro to get the TAG IDs for SGP entities and keep code DRY and this as SOT for SGP identification

/*
    2735: sgp insource
    2734: sgp pe migrated
    2801: sgp payment
    3099: sgp 360 migrated
    3132: sgp inactive
 */

{% macro sgp_tag_ids() %}
    2734, 2735, 2801, 3099, 3132
{% endmacro %}