-- macro to get the TAG IDs for PayGroup (PYG) and avoid code duplication in multiples models

/*
    1732: payasia
    1063: pay group customer
    2565: phq - pyg migration
    2564: iws - pyg migration
    2566: pb - pyg migration
 */

{% macro paygroup_tag_ids() %}
    1063,2564,2565,2566,1732
{% endmacro %}