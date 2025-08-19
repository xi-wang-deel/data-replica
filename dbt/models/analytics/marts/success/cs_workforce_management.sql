-- cs_workforce_management.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with

/*---SEEDS---*/
thresholds as (
    select *,
    1 / max_logos as segment_weight

    from {{ ref('cs_workforce_management__thresholds') }}
),
/*-----------*/

/*---SETS---*/
{% set segments = [
    'ent l1', 
    'ent l2',
    'ent l3',
    'mm l1',
    'mm l2',
    'mm l3',
    'smb l1',
    'smb l2',
    'smb l3'
] %}
/*----------*/

int_cs_workforce_management as (
    select *

    from {{ ref('int_cs_workforce_management') }}
),

revenue as (
    select
        reporting_month,
        try_cast(organization_id as numeric) as organization_id,
        sum(arr_usd) as arr_usd

    from {{ ref('int_organization_revenue_monthly') }}

    group by all
),

activities as (
    select
        sf_owner_id,
        created_date,
        sum(duration_in_mins) as total_minutes_called,
        count(activity_id) as total_calls
    from {{ ref('int_gainsight_activity_timeline') }}
    where type_name in ('Call', 'Meeting')
    group by 1, 2
),

csm_daily_enriched as (
    select
        icwm.reporting_date,
        icwm.csm_id,
        icwm.csm_name,
        icwm.csm_email,
        icwm.csm_region_final,
        icwm.csm_sub_region_final,
        icwm.csm_job_title_adjusted,
        icwm.csm_job_title_client_revenue_segment,
        icwm.csm_bob_client_ts_segment,
        icwm.csm_segment_final,
        icwm.csm_segment_final_with_peo,
        icwm.csm_manager_name,
        icwm.is_csm_ramping_up,
        icwm.is_peo_csm,
        icwm.is_last_available_reporting_date,
        icwm.is_csm_segment_overridden,

        act.total_minutes_called,
        act.total_calls,

        count(icwm.organization_id) as count_organizations,
        count(case when not icwm.is_scale then icwm.organization_id end) as count_organizations_excluding_scale,

        sum(icwm.workload_weight) as count_organizations_product_weight,
        sum(case when not icwm.is_scale then icwm.workload_weight end) as count_organizations_product_weight_excluding_scale,

        -- Organization count per CSM Segment
        {% for seg in segments %}
            count(case 
                when 
                    icwm.client_csm_segment = '{{ seg }}'
                    then icwm.organization_id
            end) as count_organizations_{{ seg | replace(" ", "") }},
            --{% if not loop.last %},{% endif %}
        {% endfor %}

        -- Organization count per CSM Segment, excluding clients in Scale
        {% for seg in segments %}
            count(case 
                when 
                    icwm.client_csm_segment = '{{ seg }}'
                    and not icwm.is_scale
                    then icwm.organization_id
            end) as count_organizations_{{ seg | replace(" ", "") }}_excluding_scale,
            --{% if not loop.last %},{% endif %}
        {% endfor %}

        sum(r.arr_usd) as csm_book_size_usd,
        sum(case when not icwm.is_scale then r.arr_usd end) as csm_book_size_usd_excluding_scale,

    from
        int_cs_workforce_management as icwm
        left join revenue as r
            on
                icwm.last_complete_month = r.reporting_month
                and icwm.organization_id = r.organization_id
        left join activities as act
            on
                icwm.reporting_date = act.created_date
                and icwm.csm_id = act.sf_owner_id

    group by all
),

calculation as (
    select
        csmde.*,
        max(case
            when
                csmde.csm_segment_final = t.segment
                and csmde.is_peo_csm = t.is_peo_csm
                then t.max_logos
        end) as max_logos,
        max(case
            when
                csmde.csm_segment_final = t.segment
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as segment_weight,
        max(case
            when
                csmde.csm_segment_final = t.segment
                and csmde.is_peo_csm = t.is_peo_csm
                then t.ideal_book_size
        end) as ideal_book_size_usd,
        max(case
            when
                t.segment = 'ent l1'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as entl1_weight,
        max(case
            when
                t.segment = 'ent l2'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as entl2_weight,
        max(case
            when
                t.segment = 'ent l3'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as entl3_weight,
        max(case
            when
                t.segment = 'mm l1'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as mml1_weight,
        max(case
            when
                t.segment = 'mm l2'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as mml2_weight,
        max(case
            when
                t.segment = 'mm l3'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as mml3_weight,
        max(case
            when
                t.segment = 'smb l1'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as smbl1_weight,
        max(case
            when
                t.segment = 'smb l2'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as smbl2_weight,
        max(case
            when
                t.segment = 'smb l3'
                and csmde.is_peo_csm = t.is_peo_csm
                then t.segment_weight
        end) as smbl3_weight

    from
        csm_daily_enriched as csmde
        left join thresholds as t
            on
                csmde.csm_region_final = t.region

    group by all
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['c.reporting_date', 'c.csm_id']) }} as unique_key,
        c.csm_id,

        -- Strings --
        c.csm_name,
        c.csm_email,
        c.csm_manager_name,
        c.csm_job_title_adjusted,
        c.csm_job_title_client_revenue_segment,
        c.csm_bob_client_ts_segment,
        c.csm_region_final,
        c.csm_sub_region_final,
        c.csm_segment_final,
        c.csm_segment_final_with_peo,

        -- Numeric --
        c.count_organizations,
        c.count_organizations_excluding_scale,
        c.count_organizations_product_weight,
        c.count_organizations_product_weight_excluding_scale,
        c.count_organizations_entl1,
        c.count_organizations_entl2,
        c.count_organizations_entl3,
        c.count_organizations_mml1,
        c.count_organizations_mml2,
        c.count_organizations_mml3,
        c.count_organizations_smbl1,
        c.count_organizations_smbl2,
        c.count_organizations_smbl3,
        c.count_organizations_entl1_excluding_scale,
        c.count_organizations_entl2_excluding_scale,
        c.count_organizations_entl3_excluding_scale,
        c.count_organizations_mml1_excluding_scale,
        c.count_organizations_mml2_excluding_scale,
        c.count_organizations_mml3_excluding_scale,
        c.count_organizations_smbl1_excluding_scale,
        c.count_organizations_smbl2_excluding_scale,
        c.count_organizations_smbl3_excluding_scale,
        c.csm_book_size_usd,
        c.csm_book_size_usd_excluding_scale,
        c.max_logos,
        c.segment_weight,
        c.ideal_book_size_usd,
        c.entl1_weight,
        c.entl2_weight,
        c.entl3_weight,
        c.mml1_weight,
        c.mml2_weight,
        c.mml3_weight,
        c.smbl1_weight,
        c.smbl2_weight,
        c.smbl3_weight,
        c.total_minutes_called,
        c.total_calls,

        -- Booleans --
        c.is_csm_ramping_up,
        c.is_peo_csm,
        c.is_last_available_reporting_date,
        c.is_csm_segment_overridden,

        -- Dates / Timestamps --
        c.reporting_date

    from
        calculation as c
)

select *

from final
