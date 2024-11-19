-- outbound_salesforce_account.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'account_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['daily'],
) }}

-- Grab orgs with prepaid payment dates since the last DAG run. If full refresh, include all orgs with those values set
with organizations as (
    select *
    from {{ ref('base_organization') }}
    where
        account_id is not null --noqa
        {% if is_incremental() %} --noqa
            and first_prepaid_invoice_payment_date >= (select max(updated_at::date) from {{ this }}) --noqa
            or last_prepaid_invoice_payment_date >= (select max(updated_at::date) from {{ this }}) --noqa
    {% else %} --noqa
        and (first_prepaid_invoice_payment_date is not null or last_prepaid_invoice_payment_date is not null) --noqa
        {% endif %} --noqa
),

dim_survey_answers as (
    select * from {{ ref('dim_integration_survey_answer_items') }}
),

-- Grab all survey answers since last DAG run
fact_survey_answers as (
    select *
    from {{ ref('fact_integration_survey_answers') }}
    {% if is_incremental() %} --noqa
        where created_at::date >= (select max(updated_at::date) from {{ this }}) --noqa
    {% endif %} --noqa
),

org_spine as ( -- Spine for all orgs that should be sent as part of the current push
    select organization_id from organizations
    union
    select organization_id from fact_survey_answers
),

survey_answers as ( -- Pivot survey answers to two columns per answer (option + free text)
    select
        fsa.organization_id,
        o.account_id,
        max(case when dsa.category_value = 'ACCOUNTING' then dsa.selected_option_value end) as deel_survey_answer_accounting,
        max(case when dsa.category_value = 'ACCOUNTING' then dsa.selected_option_free_text end) as deel_survey_free_text_accounting,
        max(case when dsa.category_value = 'PAYROLL' then dsa.selected_option_value end) as deel_survey_answer_payroll,
        max(case when dsa.category_value = 'PAYROLL' then dsa.selected_option_free_text end) as deel_survey_free_text_payroll,
        max(case when dsa.category_value = 'APPLICANT_TRACKING' then dsa.selected_option_value end) as deel_survey_answer_applicant_tracking,
        max(case when dsa.category_value = 'APPLICANT_TRACKING' then dsa.selected_option_free_text end) as deel_survey_free_text_applicant_tracking,
        max(case when dsa.category_value = 'HRIS' then dsa.selected_option_value end) as deel_survey_answer_hris,
        max(case when dsa.category_value = 'HRIS' then dsa.selected_option_free_text end) as deel_survey_free_text_hris
    from dim_survey_answers as dsa
        inner join fact_survey_answers as fsa on dsa.answer_id = fsa.answer_id
        inner join {{ ref('base_organization') }} as o on fsa.organization_id = o.organization_id
    where o.account_id is not null
    group by 1, 2
),

final as ( -- Final dataset to sync to Salesforce. Only include accounts which have either surveys or payments since last DAG run
    select
        -- IDs
        os.organization_id,
        coalesce(o.account_id, sa.account_id) as account_id,

        -- Strings
        sa.deel_survey_answer_accounting,
        sa.deel_survey_free_text_accounting,
        sa.deel_survey_answer_payroll,
        sa.deel_survey_free_text_payroll,
        sa.deel_survey_answer_applicant_tracking,
        sa.deel_survey_free_text_applicant_tracking,
        sa.deel_survey_answer_hris,
        sa.deel_survey_free_text_hris,

        -- Dates
        o.first_prepaid_invoice_payment_date as deel_first_prepaid_invoice_payment_date,
        o.last_prepaid_invoice_payment_date as deel_last_prepaid_invoice_payment_date,

        -- Timestamps
        current_timestamp as updated_at
    from org_spine as os
        left join organizations as o
            on os.organization_id = o.organization_id
        left join survey_answers as sa
            on os.organization_id = sa.organization_id
    where
        coalesce(o.organization_id, sa.organization_id) is not null
        and coalesce(o.account_id, sa.account_id) is not null
)

select * from final
