-- int_tech_stack_score.sql

{{
  config(
    materialized='table',
    schema='customer_success',
    tags=['daily']
  )
}}

{%- set invalid_inputs = "'" ~ (
    dbt_utils.get_column_values(ref('invalid_tech_stack_inputs'), 'invalid_input') | map('replace', "'", "''") | join("', '")
) ~ "'" -%}

{% set provider_columns = [
    'hris_provider',
    'contractor_eor_provider',
    'global_payroll_provider',
    'domestic_payroll_provider',
    'applicant_tracking_provider'
] %}

with cs_base as (
    select *
    from {{ ref('int_cs_base') }}
),

tech_stack_cleaned as (
    select
        *,
        {% for provider in provider_columns %}
            {% if provider in ['hris_provider','global_payroll_provider','domestic_payroll_provider'] %}
                coalesce(
                    iff({{ provider }}_main in ({{ invalid_inputs }}), null, {{ provider }}_main),
                    iff({{ provider }}_other in ({{ invalid_inputs }}), null, {{ provider }}_other)
                ) as {{ provider }}_final
            {% else %}
                iff({{ provider }} in ({{ invalid_inputs }}), null, iff({{ provider }} = 'other', '(other)', {{ provider }})) as {{ provider }}_final
            {% endif %}
        {% if not loop.last %},{% endif %}
        {% endfor %}
    from cs_base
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
        tsc.*,
        {% for provider in provider_columns %}
            iff(
                tsc.{{ provider }}_final is null
                or tsc.{{ provider }}_final = 'other',
                {% if provider == 'hris_provider' %}
                    iff(
                        left(tsc.csm_segment, 3) in ('ent', 'mm')
                        and tsc.{{ provider }}_final in ('does not use an hris', 'na - open to deelhr', 'none', 'we don’t use a hris'),
                        '(missing)',
                        coalesce(im{{ loop.index }}.mapping, tsc.{{ provider }}_final)
                    )
                {% else %}
                    '(missing)'
                {% endif %},
                coalesce(im{{ loop.index }}.mapping, tsc.{{ provider }}_final)
            ) as {{ provider }}_final_clean,
            iff(
                {{ provider }}_final_clean in ('(missing)'),
                '(missing)',
                iff({{ provider }}_final_clean = '(other)', '(other)', coalesce(im{{ loop.index }}.mapping_simplified, '(unassigned)')
                )
            ) as {{ provider }}_final_clean_simplified,
            iff(
                {{ provider }}_final_clean in ('(missing)'),
                '0. (missing)',
                iff({{ provider }}_final_clean = '(other)', '3. competitor', coalesce(im{{ loop.index }}.mapping_aggregated, '5. (unassigned)'))
            ) as {{ provider }}_final_clean_aggregated,
            coalesce(cm{{ loop.index }}.mapping, 'low risk') as {{ provider }}_risk_level,
            coalesce(cm{{ loop.index }}.risk_points, 1) as {{ provider }}_risk_points,
            iff({{ provider }}_final_clean_aggregated in ('0. (missing)', '1. (missing - client won''t disclose)'), false, true)
                as is_{{ provider }}_known,
            iff({{ provider }}_risk_level = 'high risk', true, false) as is_{{ provider }}_high_risk_competitor,
            iff(tsc.{{ provider }}_final like '%deel%', true, false) as is_{{ provider }}_deel
            {% if not loop.last %}, {% endif %}
        {% endfor %}
    from tech_stack_cleaned as tsc
        {% for i in range(1,provider_columns|length+1) %}
            left join input_mapping as im{{ i }}
                on
                    tsc.{{ provider_columns[i-1] }}_final = im{{ i }}.input
                    and im{{ i }}.field in (
                        {% if provider_columns[i-1]=='hris_provider' %}'hris'
                        {% elif provider_columns[i-1]=='contractor_eor_provider' %}'contractor / eor'
                        {% elif provider_columns[i-1]=='global_payroll_provider' %}'gp'
                        {% elif provider_columns[i-1]=='domestic_payroll_provider' %}'dp'
                        {% else %}'ats'{% endif %}
                    )
            left join competitor_mapping as cm{{ i }}
                on
                    tsc.account_owner_region = cm{{ i }}.region
                    and {{ provider_columns[i-1] }}_final_clean = cm{{ i }}.competitor
            {% endfor %}
),

calculation as (
    select
        *,
        iff(
            {% for provider in provider_columns %}
                is_{{ provider }}_high_risk_competitor
                {% if not loop.last %} or {% endif %}
            {% endfor %},
            true,
            false
        ) as has_high_risk_competitor,
        iff(
            {% for provider in provider_columns %}
                is_{{ provider }}_deel
                {% if not loop.last %} or {% endif %}
            {% endfor %},
            true,
            false
        ) as has_deel,
        -- completion and scoring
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
            + iff(is_applicant_tracking_provider_known, 1, 0)
        )
        / 5 as tech_stack_completion,
        tech_stack_completion * 5 as data_score,
        {% for provider in provider_columns %}
            iff(is_{{ provider }}_high_risk_competitor, 1, 0)
            {% if not loop.last %} + {% endif %}
        {% endfor %}
            as fields_with_high_risk_competitor,
        case
            when
                {% for provider in provider_columns %}
                    {{ provider }}_risk_level = 'high risk'
                    {% if not loop.last %} or {% endif %}
                {% endfor %}
                then 'high risk'
            when
                {% for provider in provider_columns %}
                    {{ provider }}_risk_level = 'medium risk'
                    {% if not loop.last %} or {% endif %}
                {% endfor %}
                then 'medium risk'
            when
                {% for provider in provider_columns %}
                    {{ provider }}_risk_level = 'low risk'
                    {% if not loop.last %} or {% endif %}
                {% endfor %}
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
                and is_hris_provider_known
                and hris_opportunities > 0
            )
            or (
                is_contractor_eor_provider_high_risk_competitor
                and is_contractor_eor_provider_known
                and contractor_eor_opportunities > 0
            )
            or (
                is_global_payroll_provider_high_risk_competitor
                and is_global_payroll_provider_known
                and global_payroll_opportunities > 0
            )
            or (
                is_domestic_payroll_provider_high_risk_competitor
                and is_domestic_payroll_provider_known
                and domestic_payroll_opportunities > 0
            ),
            1,
            0
        ) as consolidation_score,
        data_score + risk_score + consolidation_score as tech_stack_score
    from tech_stack_enriched
),

final as (
    select
        -- pk
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
        -- IDs
        account_id,
        organization_id,
        -- Dates
        reporting_date,
        -- Booleans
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
        -- Strings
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
        -- Numerics
        risk_level_final,
        tech_stack_completion,
        data_score,
        fields_with_high_risk_competitor,
        risk_score,
        consolidation_score,
        tech_stack_score
    from calculation
)

select *
from final
