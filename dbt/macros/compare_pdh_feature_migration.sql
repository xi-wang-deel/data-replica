{% macro compare_pdh_feature_migration(database, feature_name, metric_category='adoption',
    max_avg_pct_cnt_orgs_diff=0.5, max_avg_pp_adoption_diff=0.5) %}

{% if execute %}

{% if not database or not feature_name %}
    {% do exceptions.raise_compiler_error("Both 'database' and 'feature_name' are required arguments.") %}
{% endif %}

{% set full_table_name = database ~ '.core.int_pdh_feature_' ~ feature_name %}

{% set query_agg %}
with prod as (
    select
        reporting_date,
        feature_name,
        count(*)             as count_organizations,
        count_if(is_adopted) as count_organizations_adopted
    from transformation.core.int_organization_product_features_usage_daily
    where reporting_date between current_date - interval '45 days' and current_date - interval '1 days'
      and feature_name = '{{ feature_name }}'
    group by 1, 2
    ),

     comp as (
    select
        reporting_date,
        feature_name,
        count(*)              as count_organizations,
        count_if(is_observed) as count_organizations_adopted
    from {{ full_table_name }}
    where reporting_date between current_date - interval '45 days' and current_date - interval '1 days'
      and metric_category = '{{ metric_category }}'
    group by 1, 2
    ),

     joined as (
    select
        prod.reporting_date,
        prod.feature_name,
        prod.count_organizations                                        as cnt_old,
        prod.count_organizations_adopted                                as cnt_adopted_old,
        coalesce(cnt_adopted_old / nullifzero(cnt_old), 0) * 100        as pct_adopted_old,
        coalesce(comp.count_organizations, 0)                           as cnt_new,
        coalesce(comp.count_organizations_adopted, 0)                   as cnt_adopted_new,
        coalesce(cnt_adopted_new / nullifzero(cnt_new), 0) * 100        as pct_adopted_new,
        coalesce(abs(cnt_old - cnt_new) / nullifzero(cnt_old), 0) * 100 as pct_cnt_orgs_diff,
        abs(pct_adopted_old - pct_adopted_new)                          as pp_adoption_diff

    from prod
             left join comp on prod.reporting_date = comp.reporting_date and prod.feature_name = comp.feature_name
    ),

     agg as (
    select
        feature_name,
        avg(pct_cnt_orgs_diff)                                                     as avg_pct_cnt_orgs_diff,
        avg(pp_adoption_diff)                                                      as avg_pp_adoption_diff,
        iff(avg_pct_cnt_orgs_diff < {{ max_avg_pct_cnt_orgs_diff }}
                and avg_pp_adoption_diff < {{ max_avg_pp_adoption_diff }}, true, false) as is_migrable
    from joined
    group by 1
    )

select *
from agg
where not is_migrable
{% endset %}


{% set query_details %}
with prod as (
    select
        reporting_date,
        feature_name,
        count(*)             as count_organizations,
        count_if(is_adopted) as count_organizations_adopted
    from transformation.core.int_organization_product_features_usage_daily
    where reporting_date between current_date - interval '45 days' and current_date - interval '1 days'
      and feature_name = '{{ feature_name }}'
    group by 1, 2
    ),

     comp as (
    select
        reporting_date,
        feature_name,
        count(*)              as count_organizations,
        count_if(is_observed) as count_organizations_adopted
    from {{ full_table_name }}
    where reporting_date between current_date - interval '45 days' and current_date - interval '1 days'
      and metric_category = '{{ metric_category }}'
    group by 1, 2
    ),

      joined as (
    select
        prod.reporting_date,
        prod.count_organizations                                        as cnt_org_prod,
        coalesce(comp.count_organizations, 0)                           as cnt_org_new,
        prod.count_organizations_adopted                                as cnt_adopted_org_prod,
        coalesce(comp.count_organizations_adopted, 0)                   as cnt_adopted_org_new
    from prod
             left join comp on prod.reporting_date = comp.reporting_date and prod.feature_name = comp.feature_name
    )

select *
from joined
order by reporting_date desc
limit 5
{% endset %}

{% set results_agg = run_query(query_agg) %}

{% if results_agg|length == 0 %}
    {{ log("✅ The new implementation matches with the current one, the feature can be migrated. ✅", info=True) }}
{% endif %}

{% if results_agg|length > 0 %}
    {{ log("⚠️ There is a mismatch the adoption, the implementation is probably not the same. ⚠️", info=True) }}
    {% set results_details = run_query(query_details) %}

    {% set header = "%-14s | %-10s | %-10s | %-18s | %-18s" % ("Reporting Date", "#Orgs prod", "#Orgs new", "#Adopted orgs prod", "#Adopted orgs new") %}
    {{ log(header, info=True) }}

    {% for row in results_details.rows %}
        {% set row_str = "%-14s | %-10s | %-10s | %-18s | %-18s" % (row[0], row[1], row[2], row[3], row[4]) %}
        {{ log(row_str, info=True) }}
    {% endfor %}

{% endif %}

{% endif %}
{% endmacro %}
