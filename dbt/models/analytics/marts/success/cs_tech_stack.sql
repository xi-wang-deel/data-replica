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

organization_base as (
    select distinct
        isad.partition_date as reporting_date,
        isad.account_id,
        bo.organization_id,
        bo.csm_id as csm_id_current,
        su2.name as csm_name_current,
        su2.manager as csm_manager_name_current,
        bo.account_csm_segment as csm_segment_current,
        isad.account_csm_id as csm_id,
        su1.name as csm_name,
        su1.manager as csm_manager_name

    from
        {{ ref('int_salesforce_accounts_daily') }} as isad
        inner join {{ ref('base_organization') }} as bo
            on isad.account_id = bo.account_id
        -- Joining frb to ensure we only look at the right orgs
        inner join {{ ref('fact_revenues_base') }} as frb
            on bo.organization_id = frb.organization_id
        left join salesforce_users as su1
            on isad.account_csm_id = su1.user_id
        left join salesforce_users as su2
            on bo.csm_id = su2.user_id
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
    ]
%}

{% set escaped_inputs = invalid_inputs | map('replace', "'", "''") | list %}

{% set quoted_inputs = escaped_inputs | map('string') | join("', '") %}

{% set quoted_inputs = "'" ~ quoted_inputs ~ "'" %}

tech_stack_base as (
    select distinct
        ob.*,
        lower(ch.csm_client_segment_gc) as csm_segment,
        left(csm_segment, 3) as temp_csm_segment_aux,

        lower(ch.hris_gc) as hris_provider_main,
        lower(ch.hris_other_gc) as hris_provider_other,
        -- Need to apply an initial case when statement in this cte to prevent irrelevant info from prevailing over valuable info (e.g. hris_gc = 'other' and hris_other_gc = 'rippling' - if hris_gc isn't defaulted to null, the coalesce statement will pick 'other' instead of 'rippling')
        coalesce(
            iff(hris_provider_main in ({{ quoted_inputs }}), null, hris_provider_main),
            iff(hris_provider_other in ({{ quoted_inputs }}), null, hris_provider_other)
        ) as hris_provider_final,

        lower(ch.contractor_eor_provider_gc) as contractor_eor_provider,
        iff(contractor_eor_provider in ({{ quoted_inputs }}), null, contractor_eor_provider) as contractor_eor_provider_final,

        lower(ch.global_payroll_gc) as global_payroll_provider_main,
        lower(ch.global_payroll_other_gc) as global_payroll_provider_other,
        coalesce(
            iff(global_payroll_provider_main in ({{ quoted_inputs }}), null, global_payroll_provider_main),
            iff(global_payroll_provider_other in ({{ quoted_inputs }}), null, global_payroll_provider_other)
        ) as global_payroll_provider_final,
        
        lower(ch.domestic_payroll_gc) as domestic_payroll_provider_main,
        lower(ch.domestic_payroll_other_gc) as domestic_payroll_provider_other,
        coalesce(
            iff(domestic_payroll_provider_main in ({{ quoted_inputs }}), null, domestic_payroll_provider_main),
            iff(domestic_payroll_provider_other in ({{ quoted_inputs }}), null, domestic_payroll_provider_other)
        ) as domestic_payroll_provider_final

    from
        organization_base as ob
        left join {{ ref('stg_gainsight_deel__company_history') }} as ch
            on
                ob.organization_id = ch.organization_id_2_gc
                and ob.reporting_date = ch.partition_date
),

tech_stack_updates as (
    select distinct
        *,
        lag(hris_provider_final) over (partition by organization_id order by reporting_date asc) as hris_provider_final_day_before,
        lag(contractor_eor_provider_final)
            over (partition by organization_id order by reporting_date asc)
            as contractor_eor_provider_final_day_before,
        lag(global_payroll_provider_final)
            over (partition by organization_id order by reporting_date asc)
            as global_payroll_provider_final_day_before,
        lag(domestic_payroll_provider_final)
            over (partition by organization_id order by reporting_date asc)
            as domestic_payroll_provider_final_day_before,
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
        ) as is_domestic_payroll_provider_update

    from
        tech_stack_base

    qualify
        (is_hris_provider_update or is_contractor_eor_provider_update or is_global_payroll_provider_update or is_domestic_payroll_provider_update) = true

),

input_mapping as (
    select *

    from
        {{ ref('cs_tech_stack__input_mapping') }}
),

tech_stack_enriched as (
    select
        tsb.*,
        -- the same aggregations needs to happen in looker as well (as a duplicate) so that if any adjustments are necessary, we can immediately apply them (e.g. new values are created by the csms)
        iff(
            tsb.hris_provider_final is null 
            or (
                tsb.temp_csm_segment_aux in ('ent','mm ') 
                and tsb.hris_provider_final in (
                    'does not use an hris',
                    'na - open to deelhr',
                    'none',
                    'we don’t use a hris'
                    )
            )
            , '(missing)'
            , coalesce(im1.mapping, tsb.hris_provider_final)
        ) as hris_provider_final_clean,
        iff(hris_provider_final_clean in ('(missing)'), '0. (missing)', coalesce(im1.mapping_aggregated, '6. (unassigned)')
        ) as hris_provider_final_clean_aggregated,
        iff(hris_provider_final_clean_aggregated in ('0. (missing)', '1. (missing - client won''t disclose)'), false, true) as is_hris_provider_known,
        iff(hris_provider_final_clean_aggregated = '4. major competitor', true, false) as is_hris_provider_major_competitor,
        iff(tsb.hris_provider_final like '%deel%', true, false) as is_hris_provider_deel,
        max(case when tsu.is_hris_provider_update then tsu.reporting_date end) as last_hris_provider_update,

        iff(tsb.contractor_eor_provider_final is null, '(missing)', coalesce(im2.mapping, tsb.contractor_eor_provider_final))
            as contractor_eor_provider_final_clean,
        iff(contractor_eor_provider_final_clean in ('(missing)'), '0. (missing)', coalesce(im2.mapping_aggregated, '6. (unassigned)'))
            as contractor_eor_provider_final_clean_aggregated,
        iff(contractor_eor_provider_final_clean_aggregated = '0. (missing)', false, true) as is_contractor_eor_provider_known,
        iff(contractor_eor_provider_final_clean_aggregated = '4. major competitor', true, false) as is_contractor_eor_provider_major_competitor,
        iff(tsb.contractor_eor_provider_final like '%deel%', true, false) as is_contractor_eor_provider_deel,
        max(case when tsu.is_contractor_eor_provider_update then tsu.reporting_date end) as last_contractor_eor_provider_update,

        iff(tsb.global_payroll_provider_final is null or tsb.global_payroll_provider_final in ('other'), '(missing)', coalesce(im3.mapping, tsb.global_payroll_provider_final))
            as global_payroll_provider_final_clean,
        iff(global_payroll_provider_final_clean in ('(missing)'), '0. (missing)', coalesce(im3.mapping_aggregated, '6. (unassigned)'))
            as global_payroll_provider_final_clean_aggregated,
        iff(global_payroll_provider_final_clean_aggregated = '0. (missing)', false, true) as is_global_payroll_provider_known,
        iff(global_payroll_provider_final_clean_aggregated = '4. major competitor', true, false) as is_global_payroll_provider_major_competitor,
        iff(tsb.global_payroll_provider_final like '%deel%', true, false) as is_global_payroll_provider_deel,
        max(case when tsu.is_global_payroll_provider_update then tsu.reporting_date end) as last_global_payroll_provider_update,

        iff(tsb.domestic_payroll_provider_final is null or tsb.domestic_payroll_provider_final in ('other'), '0. missing', coalesce(im4.mapping, tsb.domestic_payroll_provider_final))
            as domestic_payroll_provider_final_clean,
        iff(domestic_payroll_provider_final_clean in ('(missing)'), '0. (missing)', coalesce(im4.mapping_aggregated, '6. (unassigned)'))
            as domestic_payroll_provider_final_clean_aggregated,
        iff(domestic_payroll_provider_final_clean_aggregated = '0. (missing)', false, true) as is_domestic_payroll_provider_known,
        iff(domestic_payroll_provider_final_clean_aggregated = '4. major competitor', true, false) as is_domestic_payroll_provider_major_competitor,
        iff(tsb.domestic_payroll_provider_final like '%deel%', true, false) as is_domestic_payroll_provider_deel,
        max(case when tsu.is_domestic_payroll_provider_update then tsu.reporting_date end) as last_domestic_payroll_provider_update,

        iff(
            is_hris_provider_major_competitor
            or is_contractor_eor_provider_major_competitor
            or is_global_payroll_provider_major_competitor
            or is_domestic_payroll_provider_major_competitor,
            true,
            false
        ) as has_major_competitor,
        iff(
            is_hris_provider_deel
            or is_contractor_eor_provider_deel
            or is_global_payroll_provider_deel
            or is_domestic_payroll_provider_deel,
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

    group by all
),

calculation as (
    select
        *,
        datediff(day, last_hris_provider_update, reporting_date) as days_since_last_hris_provider_update,
        datediff(day, last_contractor_eor_provider_update, reporting_date) as days_since_last_contractor_eor_provider_update,
        datediff(day, last_global_payroll_provider_update, reporting_date) as days_since_last_global_payroll_provider_update,
        datediff(day, last_domestic_payroll_provider_update, reporting_date) as days_since_last_domestic_payroll_provider_update,
        iff(days_since_last_hris_provider_update >= 180, true, false) as is_last_hris_provider_update_more_than_6_months_old,
        iff(days_since_last_contractor_eor_provider_update >= 180, true, false) as is_last_contractor_eor_provider_update_more_than_6_months_old,
        iff(days_since_last_global_payroll_provider_update >= 180, true, false) as is_last_global_payroll_provider_update_more_than_6_months_old,
        iff(days_since_last_domestic_payroll_provider_update >= 180, true, false) as is_last_domestic_payroll_provider_update_more_than_6_months_old,
        -- We don't want to penalise CSMs when they tried to retrieve the information but were blocked by the client
        (
            iff(
                is_hris_provider_known
                or (not is_hris_provider_known and hris_provider_final_clean_aggregated = '1. (missing - client won''t disclose)'),
                1,
                0
            )
            + iff(is_contractor_eor_provider_known, 1, 0)
            + iff(is_global_payroll_provider_known, 1, 0)
            + iff(is_domestic_payroll_provider_known, 1, 0)
        )
        / 4 as tech_stack_completion,
        tech_stack_completion * 4 as data_score,
        -- No major competitor = low risk = higher score (to be reviewed and adjusted)
        iff(not is_hris_provider_major_competitor and is_hris_provider_known, 1, 0)
        + iff(not is_contractor_eor_provider_major_competitor and is_contractor_eor_provider_known, 1, 0)
        + iff(not is_global_payroll_provider_major_competitor and is_global_payroll_provider_known, 1, 0)
        + iff(not is_domestic_payroll_provider_major_competitor and is_domestic_payroll_provider_known, 1, 0) as risk_score,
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
        last_hris_provider_update,
        last_contractor_eor_provider_update,
        last_global_payroll_provider_update,
        last_domestic_payroll_provider_update,

        -- Booleans --
        is_hris_provider_known,
        is_contractor_eor_provider_known,
        is_global_payroll_provider_known,
        is_domestic_payroll_provider_known,
        is_last_hris_provider_update_more_than_6_months_old,
        is_last_contractor_eor_provider_update_more_than_6_months_old,
        is_last_global_payroll_provider_update_more_than_6_months_old,
        is_last_domestic_payroll_provider_update_more_than_6_months_old,
        is_hris_provider_major_competitor,
        is_hris_provider_deel,
        is_contractor_eor_provider_major_competitor,
        is_contractor_eor_provider_deel,
        is_global_payroll_provider_major_competitor,
        is_global_payroll_provider_deel,
        is_domestic_payroll_provider_major_competitor,
        is_domestic_payroll_provider_deel,
        has_major_competitor,
        has_deel,

        -- Strings --
        csm_name_current,
        csm_manager_name_current,
        csm_segment_current,
        csm_name,
        csm_manager_name,
        csm_segment,
        hris_provider_main,
        hris_provider_other,
        hris_provider_final,
        hris_provider_final_clean,
        hris_provider_final_clean_aggregated,
        contractor_eor_provider,
        contractor_eor_provider_final,
        contractor_eor_provider_final_clean,
        contractor_eor_provider_final_clean_aggregated,
        global_payroll_provider_main,
        global_payroll_provider_other,
        global_payroll_provider_final,
        global_payroll_provider_final_clean,
        global_payroll_provider_final_clean_aggregated,
        domestic_payroll_provider_main,
        domestic_payroll_provider_other,
        domestic_payroll_provider_final,
        domestic_payroll_provider_final_clean,
        domestic_payroll_provider_final_clean_aggregated,

        -- Numeric --
        days_since_last_hris_provider_update,
        days_since_last_contractor_eor_provider_update,
        days_since_last_global_payroll_provider_update,
        days_since_last_domestic_payroll_provider_update,
        tech_stack_completion,
        data_score,
        risk_score,
        tech_stack_score

    from
        calculation
)

select *

from
    final
