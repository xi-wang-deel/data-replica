-- cs_tech_stack.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with salesforce_users as (
    select *

    from
        {{ ref('salesforce_users') }}
),

int_retention_organization_monthly as (
    select
        dd.date as reporting_date,
        irom.organization_id,
        irom.saas_revenue_activity_type not in ('pre_saas', 'churned', 'churn') as is_active_in_month

    from
        {{ ref('int_retention_organization_monthly') }} as irom
        left join {{ ref('int_date') }} as dd
            on irom.reporting_month = date_trunc('month', dd.date)

    where
        dd.date < current_date
),

cs_onboarding as (
    select
        organization_id,
        min(actual_go_live_date_corrected) as actual_go_live_date_corrected

    from {{ ref('cs_onboarding') }}

    group by all
),

onboarding_dates as ( -- First onboarding_completion_date record per org
    select
        organization_id_2_gc as organization_id,
        min(onboarding_completed_at_gc) as onboarding_completed_at_gc

    from {{ ref('stg_gainsight_deel__company_history') }}

    where
        onboarding_completed_at_gc is not null

    group by all
),

engagement_daily as (
    select
        *,
        -- This field will be used by Luke to track CSM engament performance
        case
            when not is_active_in_month
                then '0. Inactive'
            when has_order_form
                then '5. Has Order Form'
            when client_engagement_status = 'golden_expanding'
                then '4. Golden / Expanding'
            when client_engagement_status in ('golden_growing', 'golden_flat')
                then '3. Golden / Not Expanding'
            when client_engagement_status in ('high_engagement', 'low_engagement')
                then '2. Engaged / Not Golden'
            when client_engagement_status = 'disengaged'
                then '1. Disengaged'
        end as csm_engagement_framework_status,
        -- This field will be used by Luke to track CSM engament performance
        case
            when not is_active_in_month then 0
            when has_order_form then 4
            when client_engagement_status = 'golden_expanding' then 3
            when client_engagement_status in ('golden_growing', 'golden_flat') then 2
            when client_engagement_status in ('high_engagement', 'low_engagement') then 1
            when client_engagement_status = 'disengaged' then 0
        end as csm_engagement_framework_score

    from
        {{ ref('int_organization_engagement_daily') }}
),

opportunities as (
    select
        isod.partition_date as reporting_date,
        iso.account_id,
        count(distinct isod.opportunity_id) as open_opportunities

    from
        {{ ref('int_salesforce_opportunities_daily') }} as isod
        inner join {{ ref('int_salesforce_opportunities') }} as iso
            on
                isod.opportunity_id = iso.opportunity_id
                and iso.opportunity_created_at::date <= isod.partition_date

    where
        coalesce(lower(isod.stage_name), 'other') not in ('closed lost', 'closed won', 'unqualified', 'won')

    group by all
),

organization_enriched as (
    select distinct
        isad.partition_date as reporting_date,
        isad.account_id,
        bo.organization_id,
        lower(bo.name) as organization_name,
        lower(bo.account_owner_region) as organization_region,
        lower(bo.account_owner_sub_region) as organization_sub_region,
        bo.csm_id as csm_id_current,
        su1.name as csm_name_current,
        su1.manager_name as csm_manager_name_current,
        lower(bo.account_csm_segment) as csm_segment_current,
        isad.account_csm_id as csm_id,
        su2.name as csm_name,
        su2.manager_name as csm_manager_name,
        irom.is_active_in_month,
        coalesce(cso.actual_go_live_date_corrected, od.onboarding_completed_at_gc) as onboarding_completion_date,
        onboarding_completion_date is not null as is_onboarding_complete,
        ed.csm_engagement_framework_status as engagement_framework_status,
        ed.csm_engagement_framework_score as engagement_framework_score,
        (
            datediff(day, isad.partition_date, current_date) = 1
            or (
                id.is_month_last_day_or_now = 1
                and id.date < current_date
            )
        ) as is_month_last_day_or_yesterday,
        o.open_opportunities

    from
        {{ ref('int_salesforce_accounts_daily') }} as isad
        inner join {{ ref('base_organization') }} as bo
            on isad.account_id = bo.account_id
        -- Joining frb to ensure we only look at the right orgs
        inner join {{ ref('fact_revenues_base') }} as frb
            on bo.organization_id = frb.organization_id
        left join salesforce_users as su1
            on bo.csm_id = su1.user_id
        left join salesforce_users as su2
            on isad.account_csm_id = su2.user_id
        left join int_retention_organization_monthly as irom
            on
                bo.organization_id = irom.organization_id
                and isad.partition_date = irom.reporting_date
        left join cs_onboarding as cso
            on
                bo.organization_id = cso.organization_id
                -- need to ensure that cso.organization_id is not null (if the organization actually exists in cso) even if cso.actual_go_live_date_corrected is null
                and isad.partition_date >= coalesce(cso.actual_go_live_date_corrected, '1900-01-01')
        left join onboarding_dates as od
            on
                bo.organization_id = od.organization_id
                -- this join should only happen for self-onboarding companies (that don't exist in cs_onboarding)
                and cso.organization_id is null
                and isad.partition_date >= od.onboarding_completed_at_gc
        left join engagement_daily as ed
            on
                isad.partition_date = ed.reporting_date
                and bo.organization_id = ed.organization_id
        left join {{ ref('int_date') }} as id
            on isad.partition_date = id.date
        left join opportunities as o
            on
                isad.partition_date = o.reporting_date
                and isad.account_id = o.account_id
),

{% set invalid_inputs = [
    '-',
    'dont know',
    'n/a',
    'not confirmed',
    'tbd',
    'unknown',
    '---',
    '-----',
    '------',
    '-------',
    '--------',
    '.',
    '11 different providers',
    'ae will give deelhr demo',
    'confirming',
    'could not make out',
    'custom build for daily payrol forme very',
    'did not get this',
    "didn't mention which",
    "don't know",
    "don't know yet",
    'employer d tied to bank, need to review further.',
    'eor quote request/ not discussed',
    'exploring between deel and bamboohr',
    "hasn't been scoped",
    'hris',
    'multiple systems',
    'multiple time and attendance',
    'n/a --> what the parent company uses',
    'na',
    'need to confirm',
    'need to investigate with client',
    'never heard of the vendor, weird name',
    'non communication eor added',
    'not discussed',
    'not discussed for this op',
    'not discussed yet',
    "not id'd",
    'not revealed',
    'not sure',
    'organic; not discussed',
    'peo',
    'peo provider',
    'poc was not sure',
    'potential opps for deel as hris',
    'proposed and showed deel hr demo',
    'same as above',
    'small peo',
    'tb clarified',
    'tb confirmed',
    'tbc',
    'they use different softwares according to each team',
    'thru peo',
    'uknown',
    'unclear',
    'undisclosed',
    'undisclosed peo',
    'undisclosed peo offer hris',
    "unknown - i don't know",
    'unknown - switching to deel',
    'unknown at this moment',
    'unkown',
    'unsure',
    'using paid trial for 1 month with other provider',
    'using something',
    'will confirm on upcoming call',
    'will update once i check the recording',
    'not discussed for this opp',
    "client couldn't remember, but has 1 ee on it and no benefits."
    ]
%}

{% set escaped_inputs = invalid_inputs | map('replace', "'", "''") | list %}

{% set quoted_inputs = escaped_inputs | map('string') | join("', '") %}

{% set quoted_inputs = "'" ~ quoted_inputs ~ "'" %}

tech_stack_base as (
    select distinct
        oe.*,
        lower(ch.csm_client_segment_gc) as csm_segment,
        left(csm_segment, 3) as temp_csm_segment_aux,
        coalesce(lower(ch.csm_journey_gc) = 'escalations only', false) as is_escalations_only,
        (
            oe.is_active_in_month
            and (
                -- Prior to this date, clients assigned to the Scaled Pooled had to be excluded from the portfolio
                oe.reporting_date >= '2025-01-01'
                or csm_segment not like '%scale%'
            )
            and oe.is_onboarding_complete
            and (
                lower(oe.csm_name) = 'csm urgent assist'
                or not is_escalations_only
            )
        ) as is_included_in_portfolio,
        lower(ch.hris_gc) as hris_provider_main,
        lower(ch.hris_other_gc) as hris_provider_other,
        -- Need to apply an initial case when statement in this cte to prevent irrelevant info from prevailing over valuable info (e.g. hris_gc = 'other' and hris_other_gc = 'rippling' - if hris_gc isn't defaulted to null, the coalesce statement will pick 'other' instead of 'rippling')
        coalesce(
            iff(hris_provider_main in ({{ quoted_inputs }}) or hris_provider_main in ('other'), null, hris_provider_main),
            iff(hris_provider_other in ({{ quoted_inputs }}) or hris_provider_other in ('other'), null, hris_provider_other)
        ) as hris_provider_final,

        lower(ch.contractor_eor_provider_gc) as contractor_eor_provider,
        iff(
            contractor_eor_provider in ({{ quoted_inputs }}), null, iff(contractor_eor_provider in ('other'), '(other)', contractor_eor_provider)
        ) as contractor_eor_provider_final,

        lower(ch.global_payroll_gc) as global_payroll_provider_main,
        lower(ch.global_payroll_other_gc) as global_payroll_provider_other,
        coalesce(
            iff(
                global_payroll_provider_main in ({{ quoted_inputs }}) or global_payroll_provider_main in ('other'), null, global_payroll_provider_main
            ),
            iff(
                global_payroll_provider_other in ({{ quoted_inputs }}) or global_payroll_provider_other in ('other'),
                null,
                global_payroll_provider_other
            )
        ) as global_payroll_provider_final,

        lower(ch.domestic_payroll_gc) as domestic_payroll_provider_main,
        lower(ch.domestic_payroll_other_gc) as domestic_payroll_provider_other,
        coalesce(
            iff(
                domestic_payroll_provider_main in ({{ quoted_inputs }}) or domestic_payroll_provider_main in ('other'),
                null,
                domestic_payroll_provider_main
            ),
            iff(
                domestic_payroll_provider_other in ({{ quoted_inputs }}) or domestic_payroll_provider_other in ('other'),
                null,
                domestic_payroll_provider_other
            )
        ) as domestic_payroll_provider_final,

        lower(ch.applicant_tracking_software_gc) as applicant_tracking_provider,
        iff(
            applicant_tracking_provider in ({{ quoted_inputs }}),
            null,
            iff(applicant_tracking_provider in ('other'), '(other)', applicant_tracking_provider)
        ) as applicant_tracking_provider_final

    from
        organization_enriched as oe
        left join {{ ref('stg_gainsight_deel__company_history') }} as ch
            on
                oe.organization_id = ch.organization_id_2_gc
                and oe.reporting_date = ch.partition_date
),

tech_stack_updates as (
    select distinct
        *,
        lag(hris_provider_final)
            over (partition by organization_id order by reporting_date asc)
            as hris_provider_final_day_before,
        lag(contractor_eor_provider_final)
            over (partition by organization_id order by reporting_date asc)
            as contractor_eor_provider_final_day_before,
        lag(global_payroll_provider_final)
            over (partition by organization_id order by reporting_date asc)
            as global_payroll_provider_final_day_before,
        lag(domestic_payroll_provider_final)
            over (partition by organization_id order by reporting_date asc)
            as domestic_payroll_provider_final_day_before,
        lag(applicant_tracking_provider_final)
            over (partition by organization_id order by reporting_date asc)
            as applicant_tracking_provider_final_day_before,
        iff(
            coalesce(hris_provider_final_day_before, 'null') <> coalesce(hris_provider_final, 'null') and hris_provider_final is not null, true, false
        ) as is_hris_provider_update,
        iff(
            coalesce(contractor_eor_provider_final_day_before, 'null') <> coalesce(contractor_eor_provider_final, 'null')
            and contractor_eor_provider_final is not null,
            true,
            false
        ) as is_contractor_eor_provider_update,
        iff(
            coalesce(global_payroll_provider_final_day_before, 'null') <> coalesce(global_payroll_provider_final, 'null')
            and global_payroll_provider_final is not null,
            true,
            false
        ) as is_global_payroll_provider_update,
        iff(
            coalesce(domestic_payroll_provider_final_day_before, 'null') <> coalesce(domestic_payroll_provider_final, 'null')
            and domestic_payroll_provider_final is not null,
            true,
            false
        ) as is_domestic_payroll_provider_update,
        iff(
            coalesce(applicant_tracking_provider_final_day_before, 'null') <> coalesce(applicant_tracking_provider_final, 'null')
            and applicant_tracking_provider_final is not null,
            true,
            false
        ) as is_applicant_tracking_provider_update

    from
        tech_stack_base

    qualify
        (is_hris_provider_update or is_contractor_eor_provider_update or is_global_payroll_provider_update or is_domestic_payroll_provider_update)
        = true

),

input_mapping as (
    select *

    from
        {{ ref('cs_tech_stack__input_mapping_v4') }}
),

competitor_mapping as (
    select *

    from
        {{ ref('cs_tech_stack__competitor_mapping_v2') }}
),

tech_stack_enriched as (
    select
        tsb.*,
        -- the same aggregations needs to happen in looker as well (as a duplicate) so that if any adjustments are necessary, we can immediately apply them (e.g. new values are created by the csms)
        iff(
            tsb.hris_provider_final is null
            or tsb.hris_provider_final in ('other')
            or (
                tsb.temp_csm_segment_aux in ('ent', 'mm ')
                and tsb.hris_provider_final in (
                    'does not use an hris',
                    'na - open to deelhr',
                    'none',
                    'we don’t use a hris'
                )
            ),
            '(missing)',
            coalesce(im1.mapping, tsb.hris_provider_final)
        ) as hris_provider_final_clean,
        iff(hris_provider_final_clean in ('(missing)'), '(missing)', coalesce(im1.mapping_simplified, '(unassigned)'))
            as hris_provider_final_clean_simplified,
        iff(hris_provider_final_clean in ('(missing)'), '0. (missing)', coalesce(im1.mapping_aggregated, '5. (unassigned)')
        ) as hris_provider_final_clean_aggregated,
        coalesce(cm1.mapping, 'low risk') as hris_provider_risk_level,
        coalesce(cm1.risk_points, 1) as hris_provider_risk_points,
        iff(hris_provider_final_clean_aggregated in ('0. (missing)', '1. (missing - client won''t disclose)'), false, true) as is_hris_provider_known,
        iff(hris_provider_risk_level = 'high risk', true, false) as is_hris_provider_high_risk_competitor,
        iff(tsb.hris_provider_final like '%deel%', true, false) as is_hris_provider_deel,
        max(case when tsu.is_hris_provider_update then tsu.reporting_date end) as last_hris_provider_update,

        iff(tsb.contractor_eor_provider_final is null, '(missing)', coalesce(im2.mapping, tsb.contractor_eor_provider_final))
            as contractor_eor_provider_final_clean,
        iff(
            contractor_eor_provider_final_clean in ('(missing)'),
            '(missing)',
            iff(contractor_eor_provider_final_clean = '(other)', '(other)', coalesce(im2.mapping_simplified, '(unassigned)'))
        )
            as contractor_eor_provider_final_clean_simplified,
        iff(
            contractor_eor_provider_final_clean in ('(missing)'),
            '0. (missing)',
            iff(contractor_eor_provider_final_clean = '(other)', '3. competitor', coalesce(im2.mapping_aggregated, '5. (unassigned)'))
        )
            as contractor_eor_provider_final_clean_aggregated,
        coalesce(cm2.mapping, 'low risk') as contractor_eor_provider_risk_level,
        coalesce(cm2.risk_points, 1) as contractor_eor_provider_risk_points,
        iff(contractor_eor_provider_final_clean_aggregated = '0. (missing)', false, true) as is_contractor_eor_provider_known,
        iff(contractor_eor_provider_risk_level = 'high risk', true, false) as is_contractor_eor_provider_high_risk_competitor,
        iff(tsb.contractor_eor_provider_final like '%deel%', true, false) as is_contractor_eor_provider_deel,
        max(case when tsu.is_contractor_eor_provider_update then tsu.reporting_date end) as last_contractor_eor_provider_update,

        iff(
            tsb.global_payroll_provider_final is null or tsb.global_payroll_provider_final in ('other'),
            '(missing)',
            coalesce(im3.mapping, tsb.global_payroll_provider_final)
        )
            as global_payroll_provider_final_clean,
        iff(global_payroll_provider_final_clean in ('(missing)'), '(missing)', coalesce(im3.mapping_simplified, '(unassigned)'))
            as global_payroll_provider_final_clean_simplified,
        iff(global_payroll_provider_final_clean in ('(missing)'), '0. (missing)', coalesce(im3.mapping_aggregated, '5. (unassigned)'))
            as global_payroll_provider_final_clean_aggregated,
        coalesce(cm3.mapping, 'low risk') as global_payroll_provider_risk_level,
        coalesce(cm3.risk_points, 1) as global_payroll_provider_risk_points,
        iff(global_payroll_provider_final_clean_aggregated = '0. (missing)', false, true) as is_global_payroll_provider_known,
        iff(global_payroll_provider_risk_level = 'high risk', true, false) as is_global_payroll_provider_high_risk_competitor,
        iff(tsb.global_payroll_provider_final like '%deel%', true, false) as is_global_payroll_provider_deel,
        max(case when tsu.is_global_payroll_provider_update then tsu.reporting_date end) as last_global_payroll_provider_update,

        iff(
            tsb.domestic_payroll_provider_final is null or tsb.domestic_payroll_provider_final in ('other'),
            '(missing)',
            coalesce(im4.mapping, tsb.domestic_payroll_provider_final)
        )
            as domestic_payroll_provider_final_clean,
        iff(domestic_payroll_provider_final_clean in ('(missing)'), '(missing)', coalesce(im4.mapping_simplified, '(unassigned)'))
            as domestic_payroll_provider_final_clean_simplified,
        iff(domestic_payroll_provider_final_clean in ('(missing)'), '0. (missing)', coalesce(im4.mapping_aggregated, '5. (unassigned)'))
            as domestic_payroll_provider_final_clean_aggregated,
        coalesce(cm4.mapping, 'low risk') as domestic_payroll_provider_risk_level,
        coalesce(cm4.risk_points, 1) as domestic_payroll_provider_risk_points,
        iff(domestic_payroll_provider_final_clean_aggregated = '0. (missing)', false, true) as is_domestic_payroll_provider_known,
        iff(domestic_payroll_provider_risk_level = 'high risk', true, false) as is_domestic_payroll_provider_high_risk_competitor,
        iff(tsb.domestic_payroll_provider_final like '%deel%', true, false) as is_domestic_payroll_provider_deel,
        max(case when tsu.is_domestic_payroll_provider_update then tsu.reporting_date end) as last_domestic_payroll_provider_update,

        iff(tsb.applicant_tracking_provider_final is null, '(missing)', coalesce(im5.mapping, tsb.applicant_tracking_provider_final))
            as applicant_tracking_provider_final_clean,
        iff(
            applicant_tracking_provider_final_clean in ('(missing)'),
            '(missing)',
            iff(applicant_tracking_provider_final_clean = '(other)', '(other)', coalesce(im5.mapping_simplified, '(unassigned)'))
        )
            as applicant_tracking_provider_final_clean_simplified,
        iff(
            applicant_tracking_provider_final_clean in ('(missing)'),
            '0. (missing)',
            iff(applicant_tracking_provider_final_clean = '(other)', '3. competitor', coalesce(im5.mapping_aggregated, '5. (unassigned)'))
        )
            as applicant_tracking_provider_final_clean_aggregated,
        coalesce(cm5.mapping, 'low risk') as applicant_tracking_provider_risk_level,
        coalesce(cm5.risk_points, 1) as applicant_tracking_provider_risk_points,
        iff(applicant_tracking_provider_final_clean_aggregated = '0. (missing)', false, true) as is_applicant_tracking_provider_known,
        iff(applicant_tracking_provider_risk_level = 'high risk', true, false) as is_applicant_tracking_provider_high_risk_competitor,
        iff(tsb.applicant_tracking_provider_final like '%deel%', true, false) as is_applicant_tracking_provider_deel,
        max(case when tsu.is_applicant_tracking_provider_update then tsu.reporting_date end) as last_applicant_tracking_provider_update,

        iff(
            is_hris_provider_high_risk_competitor
            or is_contractor_eor_provider_high_risk_competitor
            or is_global_payroll_provider_high_risk_competitor
            or is_domestic_payroll_provider_high_risk_competitor
            or is_applicant_tracking_provider_high_risk_competitor,
            true,
            false
        ) as has_high_risk_competitor,
        iff(
            is_hris_provider_deel
            or is_contractor_eor_provider_deel
            or is_global_payroll_provider_deel
            or is_domestic_payroll_provider_deel
            or is_applicant_tracking_provider_deel,
            true,
            false
        ) as has_deel

    from
        tech_stack_base as tsb
        left join tech_stack_updates as tsu
            -- checks all dates on/before the current reporting date
            on
                tsb.reporting_date >= tsu.reporting_date
                and tsb.organization_id = tsu.organization_id
        left join input_mapping as im1
            on
                tsb.hris_provider_final = im1.input
                and im1.field in ('hris')
        left join input_mapping as im2
            on
                tsb.contractor_eor_provider_final = im2.input
                and im2.field in ('contractor / eor')
        left join input_mapping as im3
            on
                tsb.global_payroll_provider_final = im3.input
                and im3.field in ('gp')
        left join input_mapping as im4
            on
                tsb.domestic_payroll_provider_final = im4.input
                and im4.field in ('dp')
        left join input_mapping as im5
            on
                tsb.applicant_tracking_provider_final = im5.input
                and im5.field in ('ats')
        left join competitor_mapping as cm1
            on
                tsb.organization_region = cm1.region
                and hris_provider_final_clean = cm1.competitor
        left join competitor_mapping as cm2
            on
                tsb.organization_region = cm2.region
                and contractor_eor_provider_final_clean = cm2.competitor
        left join competitor_mapping as cm3
            on
                tsb.organization_region = cm3.region
                and global_payroll_provider_final_clean = cm3.competitor
        left join competitor_mapping as cm4
            on
                tsb.organization_region = cm4.region
                and domestic_payroll_provider_final_clean = cm4.competitor
        left join competitor_mapping as cm5
            on
                tsb.organization_region = cm5.region
                and applicant_tracking_provider_final_clean = cm5.competitor

    group by all
),

calculation as (
    select
        *,
        datediff(day, last_hris_provider_update, reporting_date) as days_since_last_hris_provider_update,
        datediff(day, last_contractor_eor_provider_update, reporting_date) as days_since_last_contractor_eor_provider_update,
        datediff(day, last_global_payroll_provider_update, reporting_date) as days_since_last_global_payroll_provider_update,
        datediff(day, last_domestic_payroll_provider_update, reporting_date) as days_since_last_domestic_payroll_provider_update,
        datediff(day, last_applicant_tracking_provider_update, reporting_date) as days_since_last_applicant_tracking_provider_update,

        iff(
            days_since_last_hris_provider_update >= 180
            or last_hris_provider_update is null
            or hris_provider_final_clean = '(missing)',
            true,
            false
        ) as is_last_hris_provider_update_more_than_6_months_old_or_missing,
        iff(
            days_since_last_contractor_eor_provider_update >= 180
            or last_contractor_eor_provider_update is null
            or contractor_eor_provider_final_clean = '(missing)',
            true,
            false
        ) as is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing,
        iff(
            days_since_last_global_payroll_provider_update >= 180
            or last_global_payroll_provider_update is null
            or global_payroll_provider_final_clean = '(missing)',
            true,
            false
        ) as is_last_global_payroll_provider_update_more_than_6_months_old_or_missing,
        iff(
            days_since_last_domestic_payroll_provider_update >= 180
            or last_domestic_payroll_provider_update is null
            or domestic_payroll_provider_final_clean = '(missing)',
            true,
            false
        ) as is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing,
        iff(
            days_since_last_applicant_tracking_provider_update >= 180
            or last_applicant_tracking_provider_update is null
            or applicant_tracking_provider_final_clean = '(missing)',
            true,
            false
        ) as is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing,

        (
            is_last_hris_provider_update_more_than_6_months_old_or_missing
            or is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing
            or is_last_global_payroll_provider_update_more_than_6_months_old_or_missing
            or is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing
            or is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing
        ) as has_any_field_more_than_6_months_old_or_missing,
        (
            not is_last_hris_provider_update_more_than_6_months_old_or_missing
            and not is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing
            and not is_last_global_payroll_provider_update_more_than_6_months_old_or_missing
            and not is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing
            and not is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing
        ) as has_all_fields_less_than_6_months_old,
        -- We don't want to penalise CSMs when they tried to retrieve the information but were blocked by the client
        (
            iff(
                is_hris_provider_known
                or (
                    not is_hris_provider_known
                    and hris_provider_final_clean_aggregated = '1. (missing - client won''t disclose)'
                ),
                1,
                0
            )
            + iff(is_contractor_eor_provider_known, 1, 0)
            + iff(is_global_payroll_provider_known, 1, 0)
            + iff(is_domestic_payroll_provider_known, 1, 0)
            + iff(is_applicant_tracking_provider_known, 1, 0)
        )
        / 5 as tech_stack_completion,
        tech_stack_completion * 5 as data_score,
        -- No major competitor = low risk = higher score (to be reviewed and adjusted)
        -- Competitor is not known = high risk
        -- ATS field does NOT count towards the risk score
        iff(is_hris_provider_high_risk_competitor, 1, 0)
        + iff(is_contractor_eor_provider_high_risk_competitor, 1, 0)
        + iff(is_global_payroll_provider_high_risk_competitor, 1, 0)
        + iff(is_domestic_payroll_provider_high_risk_competitor, 1, 0)
        + iff(is_applicant_tracking_provider_high_risk_competitor, 1, 0)
            as fields_with_high_risk_competitor,
        case
            when
                hris_provider_risk_level = 'high risk'
                or contractor_eor_provider_risk_level = 'high risk'
                or global_payroll_provider_risk_level = 'high risk'
                or domestic_payroll_provider_risk_level = 'high risk'
                or applicant_tracking_provider_risk_level = 'high risk'
                then 'high risk'
            when
                hris_provider_risk_level = 'medium risk'
                or contractor_eor_provider_risk_level = 'medium risk'
                or global_payroll_provider_risk_level = 'medium risk'
                or domestic_payroll_provider_risk_level = 'medium risk'
                or applicant_tracking_provider_risk_level = 'medium risk'
                then 'medium risk'
            when
                hris_provider_risk_level = 'low risk'
                or contractor_eor_provider_risk_level = 'low risk'
                or global_payroll_provider_risk_level = 'low risk'
                or domestic_payroll_provider_risk_level = 'low risk'
                or applicant_tracking_provider_risk_level = 'low risk'
                then 'low risk'
            else 'no risk'
        end as risk_level_final,
        (
            hris_provider_risk_points
            + contractor_eor_provider_risk_points
            + global_payroll_provider_risk_points
            + domestic_payroll_provider_risk_points
        ) as risk_score,
        data_score + risk_score as tech_stack_score

    from
        tech_stack_enriched
),

final as (
    select distinct
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
        account_id,
        organization_id,
        csm_id_current,
        csm_id,

        -- Dates / Timestamps --
        reporting_date,
        onboarding_completion_date,
        last_hris_provider_update,
        last_contractor_eor_provider_update,
        last_global_payroll_provider_update,
        last_domestic_payroll_provider_update,
        last_applicant_tracking_provider_update,

        -- Booleans --
        is_active_in_month,
        is_onboarding_complete,
        is_month_last_day_or_yesterday,
        is_included_in_portfolio,
        is_hris_provider_known,
        is_hris_provider_high_risk_competitor,
        is_hris_provider_deel,
        is_contractor_eor_provider_known,
        is_contractor_eor_provider_high_risk_competitor,
        is_contractor_eor_provider_deel,
        is_global_payroll_provider_known,
        is_global_payroll_provider_high_risk_competitor,
        is_global_payroll_provider_deel,
        is_domestic_payroll_provider_known,
        is_domestic_payroll_provider_high_risk_competitor,
        is_domestic_payroll_provider_deel,
        is_applicant_tracking_provider_known,
        is_applicant_tracking_provider_high_risk_competitor,
        is_applicant_tracking_provider_deel,
        has_high_risk_competitor,
        has_deel,
        is_last_hris_provider_update_more_than_6_months_old_or_missing,
        is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing,
        is_last_global_payroll_provider_update_more_than_6_months_old_or_missing,
        is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing,
        is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing,
        has_any_field_more_than_6_months_old_or_missing,
        has_all_fields_less_than_6_months_old,
        (
            (
                risk_score >= 3
                and engagement_framework_score >= 1
            )
            or (
                risk_score >= 2
                and risk_score < 3
                and engagement_framework_score >= 2
            )
            or (
                risk_score >= 1
                and risk_score < 2
                and engagement_framework_score >= 3
            )
            or (
                risk_score >= 0
                and risk_score < 1
                and engagement_framework_score = 4
            )
        ) as is_protected_client,

        -- Strings --
        organization_name,
        organization_region,
        organization_sub_region,
        csm_name_current,
        csm_manager_name_current,
        csm_segment_current,
        csm_name,
        csm_manager_name,
        csm_segment,
        engagement_framework_status,
        hris_provider_main,
        hris_provider_other,
        hris_provider_final,
        hris_provider_final_clean,
        hris_provider_final_clean_simplified,
        hris_provider_final_clean_aggregated,
        hris_provider_risk_level,
        contractor_eor_provider,
        contractor_eor_provider_final,
        contractor_eor_provider_final_clean,
        contractor_eor_provider_final_clean_simplified,
        contractor_eor_provider_final_clean_aggregated,
        contractor_eor_provider_risk_level,
        global_payroll_provider_main,
        global_payroll_provider_other,
        global_payroll_provider_final,
        global_payroll_provider_final_clean,
        global_payroll_provider_final_clean_simplified,
        global_payroll_provider_final_clean_aggregated,
        global_payroll_provider_risk_level,
        domestic_payroll_provider_main,
        domestic_payroll_provider_other,
        domestic_payroll_provider_final,
        domestic_payroll_provider_final_clean,
        domestic_payroll_provider_final_clean_simplified,
        domestic_payroll_provider_final_clean_aggregated,
        domestic_payroll_provider_risk_level,
        applicant_tracking_provider,
        applicant_tracking_provider_final,
        applicant_tracking_provider_final_clean,
        applicant_tracking_provider_final_clean_simplified,
        applicant_tracking_provider_final_clean_aggregated,
        applicant_tracking_provider_risk_level,
        risk_level_final,

        -- Numeric --
        engagement_framework_score,
        open_opportunities,
        days_since_last_hris_provider_update,
        days_since_last_contractor_eor_provider_update,
        days_since_last_global_payroll_provider_update,
        days_since_last_domestic_payroll_provider_update,
        days_since_last_applicant_tracking_provider_update,
        tech_stack_completion,
        data_score,
        fields_with_high_risk_competitor,
        risk_score,
        tech_stack_score

    from
        calculation
)

select *

from
    final
