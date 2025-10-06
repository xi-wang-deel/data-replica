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
    select
        *,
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

long_term_pto as (
    select *

    from {{ ref('dim_deelers_absences') }}

    where days_out >= 30
),

int_cs_workforce_management_with_pto as (
    select
        icwm.*,
        ltp.work_email is not null as is_long_term_pto
    from
        {{ ref('int_cs_workforce_management') }} as icwm
        left join long_term_pto as ltp
            on
                icwm.csm_email = ltp.work_email
                and icwm.reporting_date >= ltp.pto_start_date
                and icwm.reporting_date <= ltp.pto_end_date

    -- CSMs flagged as acting as team leads should not be taken into account when estimating capacity
    where not icwm.is_csm_team_lead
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
    where type_name = 'Call'
    group by 1, 2
),

csm_daily_enriched as (
    select
        icwmwp.reporting_date,
        icwmwp.csm_id,
        icwmwp.csm_name,
        icwmwp.csm_email,
        icwmwp.csm_region,
        icwmwp.csm_sub_region,
        icwmwp.csm_bob_region,
        icwmwp.csm_bob_sub_region,
        icwmwp.csm_region_final,
        icwmwp.csm_sub_region_final,
        icwmwp.csm_job_title_adjusted,
        icwmwp.csm_job_title_client_revenue_segment,
        icwmwp.csm_bob_client_ts_segment,
        icwmwp.csm_segment_final,
        icwmwp.csm_segment_final_with_peo,
        icwmwp.csm_manager_name,
        icwmwp.is_csm_ramping_up,
        icwmwp.is_peo_csm,
        icwmwp.is_csm_segment_overridden,
        icwmwp.is_last_available_reporting_date,
        icwmwp.is_last_available_reporting_date_of_month,
        icwmwp.is_long_term_pto,

        act.total_minutes_called,
        act.total_calls,

        count(icwmwp.organization_id) as count_organizations,
        count(case when not icwmwp.is_scale then icwmwp.organization_id end) as count_organizations_excluding_scale,

        sum(icwmwp.workload_weight) as count_organizations_product_weight,
        sum(case when not icwmwp.is_scale then icwmwp.workload_weight end) as count_organizations_product_weight_excluding_scale,

        -- Organization count per CSM Segment
        {% for seg in segments %}
            count(case
                when
                    icwmwp.client_csm_segment = '{{ seg }}'
                    then icwmwp.organization_id
            end) as count_organizations_{{ seg | replace(" ", "") }},
        {% endfor %}

        -- Organization count per CSM Segment, excluding clients in Scale
        {% for seg in segments %}
            count(case
                when
                    icwmwp.client_csm_segment = '{{ seg }}'
                    and not icwmwp.is_scale
                    then icwmwp.organization_id
            end) as count_organizations_{{ seg | replace(" ", "") }}_excluding_scale,
        {% endfor %}

        sum(r.arr_usd) as csm_book_size_usd,
        sum(case when not icwmwp.is_scale then r.arr_usd end) as csm_book_size_usd_excluding_scale
    from
        int_cs_workforce_management_with_pto as icwmwp
        left join revenue as r
            on
                icwmwp.last_complete_month = r.reporting_month
                and icwmwp.organization_id = r.organization_id
        left join activities as act
            on
                icwmwp.reporting_date = act.created_date
                and icwmwp.csm_id = act.sf_owner_id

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
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'csm_id']) }} as unique_key,
        csm_id,

        -- Strings --
        csm_name,
        csm_email,
        csm_manager_name,
        csm_job_title_adjusted,
        csm_job_title_client_revenue_segment,
        csm_bob_client_ts_segment,
        csm_region,
        csm_sub_region,
        csm_bob_region,
        csm_bob_sub_region,
        csm_region_final,
        csm_sub_region_final,
        csm_segment_final,
        csm_segment_final_with_peo,
        -- Numeric --
        count_organizations,
        count_organizations_excluding_scale,
        count_organizations_product_weight,
        count_organizations_product_weight_excluding_scale,
        count_organizations_entl1,
        count_organizations_entl2,
        count_organizations_entl3,
        count_organizations_mml1,
        count_organizations_mml2,
        count_organizations_mml3,
        count_organizations_smbl1,
        count_organizations_smbl2,
        count_organizations_smbl3,
        count_organizations_entl1_excluding_scale,
        count_organizations_entl2_excluding_scale,
        count_organizations_entl3_excluding_scale,
        count_organizations_mml1_excluding_scale,
        count_organizations_mml2_excluding_scale,
        count_organizations_mml3_excluding_scale,
        count_organizations_smbl1_excluding_scale,
        count_organizations_smbl2_excluding_scale,
        count_organizations_smbl3_excluding_scale,
        csm_book_size_usd,
        csm_book_size_usd_excluding_scale,
        max_logos,
        max_logos * 0.8 as max_logos_80perc,
        segment_weight,
        segment_weight / 0.8 as segment_weight_80perc,
        ideal_book_size_usd,
        entl1_weight,
        entl1_weight / 0.8 as entl1_weight_80perc,
        entl2_weight,
        entl2_weight / 0.8 as entl2_weight_80perc,
        entl3_weight,
        entl3_weight / 0.8 as entl3_weight_80perc,
        mml1_weight,
        mml1_weight / 0.8 as mml1_weight_80perc,
        mml2_weight,
        mml2_weight / 0.8 as mml2_weight_80perc,
        mml3_weight,
        mml3_weight / 0.8 as mml3_weight_80perc,
        smbl1_weight,
        smbl1_weight / 0.8 as smbl1_weight_80perc,
        smbl2_weight,
        smbl2_weight / 0.8 as smbl2_weight_80perc,
        smbl3_weight,
        smbl3_weight / 0.8 as smbl3_weight_80perc,
        total_minutes_called,
        total_calls,

        -- Booleans --
        is_csm_ramping_up,
        is_peo_csm,
        is_csm_segment_overridden,
        is_last_available_reporting_date,
        is_last_available_reporting_date_of_month,
        is_long_term_pto,

        -- Dates / Timestamps --
        reporting_date

    from
        calculation
)

select *
from final
