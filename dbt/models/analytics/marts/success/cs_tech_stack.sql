-- cs_tech_stack.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['bi_daily']
  )
}}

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
    "client couldn't remember, but has 1 ee on it and no benefits.",
    '---------',
    "tbd (cfo didn't know)",
    'unknown, just implemented a new tool (likely hailey)',
    'will check with client',
    'plan to move to sap successfactors at end of 2025-beg 2026',
    'first time contractor eor / no previous provider',
    'many',
    'use an outsourcing company',
    'our payroll process is managed by a third-party provider',
    'third-party provider.',
    'did not disclose',
    'third parties, different for different locations',
    'multiple providers',
    'varies by entity',
    'use an outsourcing company',
    'currently use external consultants',
    'our payroll process is managed by a third-party provider',
    "unknown - i don't kno",
    'use different software for each country',
    'uses a cpa',
    'idk',
    'i dont know',
    'unkonw',
    'payroll',
    'n/d',
    'unk',
    'wd',
    'payless jose autom',
    'ireland',
    'employee',
    'llc s corp',
    'positive',
    'salaris administratie',
    'practice',
    'x',
    'not defined yet',
    'evaluating deel',
    'nitrous',
    'may review deel peo',
    'in school',
    'n.a',
    'netherlands',
    'mercado paulo',
    'manage',
    'bracks',
    'us',
    'uk',
    'sweet salami',
    'uk jersey, turkey',
    'kata',
    'hargal',
    'into it',
    'aolic platform',
    'outils',
    'take on',
    'instafart',
    'checker',
    'bob',
    '1099',
    'factset',
    'scb pension',
    'engage video',
    'nextiage',
    'agente ciarra',
    "hadn't heard of it",
    'with other company',
    "payroll systems hris's",
    'remnisence',
    'evaluating ukg from paylocity',
    'luka',
    'one uni',
    'name unknown',
    'apache',
    'a3'
    ]
%}

{% set quoted_inputs = "'" ~ (invalid_inputs | map('replace', "'", "''") | map('string') | join("', '")) ~ "'" %}

{% set provider_columns = [
    'hris_provider',
    'contractor_eor_provider',
    'global_payroll_provider',
    'domestic_payroll_provider',
    'applicant_tracking_provider'
] %}

with

organization_enriched as (
    select *

    from {{ ref('int_cs_tech_stack_daily') }}
),

aux as (
    select max(reporting_date) as max_reporting_date

    from organization_enriched
),

company_history as (
    select
        organization_id,
        partition_date,
        csm_segment,
        left(csm_segment, 3) as temp_csm_segment_aux,
        csm_journey,
        coalesce(csm_journey = 'escalations only', false) as is_escalations_only,
        hris_provider_main,
        hris_provider_other,
        contractor_eor_provider,
        global_payroll_provider_main,
        global_payroll_provider_other,
        domestic_payroll_provider_main,
        domestic_payroll_provider_other,
        applicant_tracking_provider,
        churned_reason,
        churned_sub_reason,
        churned_addressable

    from {{ ref('int_gs_company_history') }}
),

tech_stack_base as (
    select
        oe.*,
        -- company history
        ch.csm_segment,
        ch.temp_csm_segment_aux,
        ch.csm_journey,
        ch.is_escalations_only,
        ch.hris_provider_main,
        ch.hris_provider_other,
        ch.contractor_eor_provider,
        ch.global_payroll_provider_main,
        ch.global_payroll_provider_other,
        ch.domestic_payroll_provider_main,
        ch.domestic_payroll_provider_other,
        ch.applicant_tracking_provider,
        ch.churned_reason,
        ch.churned_sub_reason,
        ch.churned_addressable,
        (
            oe.is_active_in_month
            and (
                -- Prior to this date, clients assigned to the Scaled Pooled had to be excluded from the portfolio
                oe.reporting_date >= '2025-01-01'
                or ch.csm_segment not like '%scale%'
            )
            and (
                lower(oe.csm_name) = 'csm urgent assist'
                or not ch.is_escalations_only
            )
        ) as is_included_in_portfolio,
        {% for column in provider_columns %}
            {% if column in ['hris_provider', 'global_payroll_provider', 'domestic_payroll_provider'] %}
                -- Prioritize "main" provider unless it's excluded ({{ quoted_inputs }}) or 'other'; otherwise, use "other".
                coalesce(
                    iff(
                        ch.{{ column }}_main in ({{ quoted_inputs }}) or ch.{{ column }}_main = 'other',
                        null,
                        ch.{{ column }}_main -- Use the "main" provider if valid
                    ),
                    iff(
                        ch.{{ column }}_other in ({{ quoted_inputs }}) or ch.{{ column }}_other = 'other',
                        null,
                        ch.{{ column }}_other -- Use the "other" provider if "main" is NULL or invalid
                    )
                ) as {{ column }}_final
            {% else %}
                -- Set to NULL if excluded ({{ quoted_inputs }}), '(other)' if marked as 'other', otherwise keep the original name.
                iff(
                    ch.{{ column }} in ({{ quoted_inputs }}),
                    null, -- Mark as NULL if provider is in the excluded list
                    iff(ch.{{ column }} = 'other', '(other)', ch.{{ column }}) -- Convert 'other' to '(other)'
                ) as {{ column }}_final
            {% endif %}
            {% if not loop.last %},{% endif %}
        {% endfor %}

    from
        organization_enriched as oe
        left join company_history as ch
            on
                oe.organization_id = ch.organization_id
                and oe.reporting_date = ch.partition_date
),

tech_stack_base_with_key as (
    {%- set final_columns = [] -%}
    {%- for column in provider_columns -%}
        {%- do final_columns.append(column ~ '_final') -%}
    {%- endfor -%}
    select
        *,
        {{ dbt_utils.generate_surrogate_key(final_columns) }} as provider_surrogate_key

    from tech_stack_base
),

tech_stack_lagged as (
    select
        current_day.*,
        -- Retrieve the surrogate key from the previous day's record
        prev_day.provider_surrogate_key as provider_surrogate_key_day_before,
        {% for column in provider_columns %}
            -- Fetch the previous day's value for each provider column
            prev_day.{{ column }}_final as {{ column }}_final_day_before
        {% if not loop.last %},{% endif %}
        {% endfor %}

    from
        tech_stack_base_with_key as current_day
        -- Perform a left join to get the previous day's data for comparison
        left join tech_stack_base_with_key as prev_day
            on
                current_day.organization_id = prev_day.organization_id
                and current_day.reporting_date = prev_day.reporting_date + interval '1 day'
),

filtered_tech_stack as (
    select *

    from tech_stack_lagged

    where
        -- Keep only rows where at least one provider column has changed compared to the previous day
        {% for column in provider_columns %}
            {{ column }}_final is distinct from {{ column }}_final_day_before
        {% if not loop.last %}or{% endif %}
        {% endfor %}
),

tech_stack_updates as (
    select
        organization_id,
        {% for column in provider_columns %}
        -- Determine the most recent reporting_date when a provider column changed
            max(case
                when {{ column }}_final is distinct from {{ column }}_final_day_before
                    then reporting_date
            end) as last_{{ column }}_update
        {% if not loop.last %},{% endif %}
        {% endfor %}

    from filtered_tech_stack -- Use filtered dataset to track actual changes

    group by 1
),

input_mapping as (
    select *

    from {{ ref('cs_tech_stack__input_mapping') }}
),

competitor_mapping as (
    select *

    from {{ ref('cs_tech_stack__competitor_mapping') }}
),

tech_stack_enriched as (
    select
        tsb.*,
        -- latest updates
        tsu.last_hris_provider_update,
        tsu.last_contractor_eor_provider_update,
        tsu.last_global_payroll_provider_update,
        tsu.last_domestic_payroll_provider_update,
        tsu.last_applicant_tracking_provider_update,
        {% for column in provider_columns %}
            -- Standardize provider name by handling missing/null cases and applying mappings
            iff(
                tsb.{{ column }}_final is null  -- If provider data is missing
                or tsb.{{ column }}_final in ('other'),  -- If explicitly marked as 'other'

                {% if column == 'hris' %}
                    -- Special handling for HRIS providers when segment is 'ent' or 'mm'
                    iff(
                        tsb.temp_csm_segment_aux in ('ent', 'mm ')
                        and tsb.{{ column }}_final in (
                            'does not use an hris',
                            'na - open to deelhr',
                            'none',
                            'we don’t use a hris'
                        ),
                        '(missing)',  -- Treat as missing if conditions are met
                        coalesce(im{{ loop.index }}.mapping, tsb.{{ column }}_final)  -- Apply mapping if available
                    )
                {% else %}
                    '(missing)'  -- Default missing value for other providers
                {% endif %},

                coalesce(im{{ loop.index }}.mapping, tsb.{{ column }}_final)  -- Apply mapping if provider is valid
            ) as {{ column }}_final_clean,

            -- Standardized and simplified provider name
            iff(
                {{ column }}_final_clean in ('(missing)'),
                '(missing)', -- If provider data is missing, label it explicitly
                iff(
                    {{ column }}_final_clean = '(other)', '(other)', -- If provider is unknown, categorize as "(other)"
                    coalesce(im{{ loop.index }}.mapping_simplified, '(unassigned)')
                ) -- Map provider name, default to "(unassigned)"
            ) as {{ column }}_final_clean_simplified,

            -- Categorized provider type with a ranking-based label
            iff(
                {{ column }}_final_clean in ('(missing)'), -- Highest priority for missing data
                '0. (missing)',
                iff({{ column }}_final_clean = '(other)', '3. competitor', coalesce(im{{ loop.index }}.mapping_aggregated, '5. (unassigned)'))
            ) as {{ column }}_final_clean_aggregated, -- Use mapping, default to lowest priority "(unassigned)"

            -- Provider risk level (default to 'low risk' if no mapping is found)
            coalesce(cm{{ loop.index }}.mapping, 'low risk') as {{ column }}_risk_level,

            -- Assigned risk points for provider (default to 1 if not mapped)
            coalesce(cm{{ loop.index }}.risk_points, 1) as {{ column }}_risk_points,

            -- Flag: Is the provider known?
            iff({{ column }}_final_clean_aggregated in ('0. (missing)', '1. (missing - client won''t disclose)'), false, true)
                as is_{{ column }}_known,

            -- Flag: Is the provider a high-risk competitor?
            iff({{ column }}_risk_level = 'high risk', true, false) as is_{{ column }}_high_risk_competitor,

            -- Flag: Is the provider Deel?
            iff(tsb.{{ column }}_final like '%deel%', true, false) as is_{{ column }}_deel,
        {% endfor %}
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
        -- Checks all dates on/before the current reporting date
        left join tech_stack_updates as tsu
            on
                tsb.organization_id = tsu.organization_id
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
                {% for column in provider_columns %}
            -- Left join competitor_mapping to get risk level and risk points for each provider
            left join competitor_mapping as cm{{ loop.index }}
                on
                    tsb.organization_region = cm{{ loop.index }}.region
                    and {{ column }}_final_clean = cm{{ loop.index }}.competitor
                {% endfor %}
),

calculation as (
    select
        *,
        {% for provider in provider_columns %}
            -- Calculate the number of days since the last recorded provider update
            datediff(day, last_{{ provider }}_update, reporting_date) as days_since_last_{{ provider }}_update,
            -- Flag accounts where the provider update is outdated (more than 6 months) or missing
            iff(
                days_since_last_{{ provider }}_update >= 180 -- More than 180 days since the last update
                or last_{{ provider }}_update is null -- No recorded update for this provider
                or {{ provider }}_final_clean = '(missing)', -- Provider is explicitly marked as missing
                true, -- Mark as outdated or missing
                false -- Otherwise, it's considered recent
            ) as is_last_{{ provider }}_update_more_than_6_months_old_or_missing,
        {% endfor %}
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
        iff(
            (
                not is_hris_provider_high_risk_competitor
                and not is_contractor_eor_provider_high_risk_competitor
                and not is_global_payroll_provider_high_risk_competitor
                and not is_domestic_payroll_provider_high_risk_competitor
            )
            or (
                is_hris_provider_high_risk_competitor
                -- consolidation score is only relevant when there's an actual high risk competitor
                -- since missing fields are treated as high risk, they must be excluded
                and is_hris_provider_known
                and hris_opportunities > 0
            )
            or (
                is_contractor_eor_provider_high_risk_competitor
                -- consolidation score is only relevant when there's an actual high risk competitor
                -- since missing fields are treated as high risk, they must be excluded
                and is_contractor_eor_provider_known
                and contractor_eor_opportunities > 0
            )
            or (
                is_global_payroll_provider_high_risk_competitor
                -- consolidation score is only relevant when there's an actual high risk competitor
                -- since missing fields are treated as high risk, they must be excluded
                and is_global_payroll_provider_known
                and global_payroll_opportunities > 0
            )
            or (
                is_domestic_payroll_provider_high_risk_competitor
                -- consolidation score is only relevant when there's an actual high risk competitor
                -- since missing fields are treated as high risk, they must be excluded
                and is_domestic_payroll_provider_known
                and domestic_payroll_opportunities > 0
            ),
            1,
            0
        ) as consolidation_score,
        data_score + risk_score + consolidation_score as tech_stack_score,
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
        ) as is_protected_client
    from
        tech_stack_enriched
),

final as (
    select
        -- IDs --
        {{ dbt_utils.generate_surrogate_key(['c.reporting_date', 'c.organization_id']) }} as unique_key,
        c.account_id,
        c.organization_id,
        c.csm_id_current,
        c.csm_id,

        -- Dates / Timestamps --
        c.reporting_date,
        c.last_csm_assignment_date,
        c.last_hris_provider_update,
        c.last_contractor_eor_provider_update,
        c.last_global_payroll_provider_update,
        c.last_domestic_payroll_provider_update,
        c.last_applicant_tracking_provider_update,

        -- Booleans --
        c.is_active_in_month,
        c.has_order_form,
        c.is_escalations_only,
        c.is_month_last_day_or_yesterday,
        c.is_included_in_portfolio,
        c.is_hris_provider_known,
        c.is_hris_provider_high_risk_competitor,
        c.is_hris_provider_deel,
        c.is_contractor_eor_provider_known,
        c.is_contractor_eor_provider_high_risk_competitor,
        c.is_contractor_eor_provider_deel,
        c.is_global_payroll_provider_known,
        c.is_global_payroll_provider_high_risk_competitor,
        c.is_global_payroll_provider_deel,
        c.is_domestic_payroll_provider_known,
        c.is_domestic_payroll_provider_high_risk_competitor,
        c.is_domestic_payroll_provider_deel,
        c.is_applicant_tracking_provider_known,
        c.is_applicant_tracking_provider_high_risk_competitor,
        c.is_applicant_tracking_provider_deel,
        c.has_high_risk_competitor,
        c.has_deel,
        c.is_last_hris_provider_update_more_than_6_months_old_or_missing,
        c.is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing,
        c.is_last_global_payroll_provider_update_more_than_6_months_old_or_missing,
        c.is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing,
        c.is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing,
        c.has_any_field_more_than_6_months_old_or_missing,
        c.has_all_fields_less_than_6_months_old,
        c.is_protected_client,
        coalesce(
            c.hris_provider_final_clean = 'rippling'
            or c.contractor_eor_provider_final_clean = 'rippling'
            or c.global_payroll_provider_final_clean = 'rippling'
            or c.domestic_payroll_provider_final_clean = 'rippling'
            or c.applicant_tracking_provider_final_clean = 'rippling',
            false
        ) as has_rippling,
        aux.max_reporting_date is not null as is_last_available_reporting_date,

        -- Strings --
        c.organization_name,
        c.organization_region,
        c.organization_sub_region,
        c.csm_name_current,
        c.csm_manager_name_current,
        c.csm_segment_current,
        c.csm_name,
        c.csm_manager_name,
        c.csm_segment,
        c.csm_journey,
        c.engagement_framework_status,
        c.hris_provider_main,
        c.hris_provider_other,
        c.hris_provider_final,
        c.hris_provider_final_clean,
        c.hris_provider_final_clean_simplified,
        c.hris_provider_final_clean_aggregated,
        c.hris_provider_risk_level,
        c.contractor_eor_provider,
        c.contractor_eor_provider_final,
        c.contractor_eor_provider_final_clean,
        c.contractor_eor_provider_final_clean_simplified,
        c.contractor_eor_provider_final_clean_aggregated,
        c.contractor_eor_provider_risk_level,
        c.global_payroll_provider_main,
        c.global_payroll_provider_other,
        c.global_payroll_provider_final,
        c.global_payroll_provider_final_clean,
        c.global_payroll_provider_final_clean_simplified,
        c.global_payroll_provider_final_clean_aggregated,
        c.global_payroll_provider_risk_level,
        c.domestic_payroll_provider_main,
        c.domestic_payroll_provider_other,
        c.domestic_payroll_provider_final,
        c.domestic_payroll_provider_final_clean,
        c.domestic_payroll_provider_final_clean_simplified,
        c.domestic_payroll_provider_final_clean_aggregated,
        c.domestic_payroll_provider_risk_level,
        c.applicant_tracking_provider,
        c.applicant_tracking_provider_final,
        c.applicant_tracking_provider_final_clean,
        c.applicant_tracking_provider_final_clean_simplified,
        c.applicant_tracking_provider_final_clean_aggregated,
        c.applicant_tracking_provider_risk_level,
        c.risk_level_final,
        c.churned_reason,
        c.churned_sub_reason,
        c.churned_addressable,
        -- When we extend this to other competitors (besides from Rippling)
        --, we can perhaps start leveraging the has_high_risk_competitor flag that we already built!
        case
            when 
                has_rippling then
                case
                    when
                        c.is_eor_only
                        and c.active_eor_contracts < 10
                        then '1. Red'
                    when
                        c.is_eor_only
                        and c.active_eor_contracts between 10 and 20
                        then '2. Orange'
                    when
                        c.is_eor_and_gp_only
                        and (
                            c.domestic_payroll_provider_final_clean = 'Rippling'
                            or c.hris_provider_final_clean = 'Rippling'
                        )
                        then '3. Yellow'
                    else '4. Green'
                end
            else '0. No High-Risk Competitor'
        end as high_risk_competitor_segmentation,

        -- Numeric --
        c.engagement_framework_score,
        c.open_opportunities,
        c.days_since_last_hris_provider_update,
        c.days_since_last_contractor_eor_provider_update,
        c.days_since_last_global_payroll_provider_update,
        c.days_since_last_domestic_payroll_provider_update,
        c.days_since_last_applicant_tracking_provider_update,
        c.tech_stack_completion,
        c.data_score,
        c.fields_with_high_risk_competitor,
        c.risk_score,
        c.consolidation_score,
        c.tech_stack_score

    from
        calculation as c
        left join aux
            on c.reporting_date = aux.max_reporting_date
)

select *

from final
