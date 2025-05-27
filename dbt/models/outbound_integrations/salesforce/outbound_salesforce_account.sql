-- outbound_salesforce_account.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'account_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce'],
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

current_field_values_salesforce as ( -- current values for fields to be pushed, per account in Salesforce
    select
        account_id,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'crediting_window_start_date', 'crediting_window_end_date',
            'adjusted_crediting_window_end_date']) }} as crediting_dates_id,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'total_overdue_eor_work_invoices_usd',
            'overdue_eor_invoice_expected_payment_date']) }} as overdue_invoices_id,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'vendor_country', 'vendor_employees', 'vendor_industry']) }} as enrichment_id
    from {{ ref('stg_salesforce_deel__accounts') }}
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

crediting_windows as ( -- crediting windows per account in admin
    select
        account_id,
        organization_id,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'crediting_window_start', 'crediting_window_end_original',
            'crediting_window_end']) }} as crediting_dates_id,
        crediting_window_start,
        crediting_window_end_original,
        crediting_window_end
    from {{ ref('base_organization') }}
),

crediting_windows_delta as ( -- crediting windows that differ in admin vs Salesforce
    select
        cwa.account_id,
        cwa.organization_id,
        cwa.crediting_window_start as deel_crediting_window_start_date,
        cwa.crediting_window_end_original as deel_crediting_window_end_date,
        cwa.crediting_window_end as deel_adjusted_crediting_window_end_date
    from
        crediting_windows as cwa
        left join current_field_values_salesforce as cws
            on cwa.account_id = cws.account_id
    where
        cws.account_id is null
        or cwa.crediting_dates_id != cws.crediting_dates_id
),

overdue_invoices as (
    select
        sa.sf_account_id as account_id,
        coi.organization_id,
        sum(coi.amount_usd) as total_overdue_eor_work_invoices_usd,
        dateadd(days, 0 - max(coi.days_overdue), current_date) as overdue_eor_invoice_expected_payment_date,
        {{ dbt_utils.generate_surrogate_key(['sa.sf_account_id', 'total_overdue_eor_work_invoices_usd',
            'overdue_eor_invoice_expected_payment_date']) }} as overdue_invoices_id
    from
        {{ ref('int_cached_overdue_invoices') }} as coi
        left join {{ ref('stg_deel_public__salesforce_accounts') }} as sa
            on coi.organization_id = sa.organization_id
    where
        coi.product_category = 'EOR'
        and coi.invoice_category = 'WORK'
        and coi.is_overdue_now
    group by 1, 2
),

overdue_invoices_delta as ( -- Only select accounts where admin info differs from what's already on Salesforce
    select
        oia.account_id,
        oia.organization_id,
        oia.total_overdue_eor_work_invoices_usd,
        oia.overdue_eor_invoice_expected_payment_date
    from
        overdue_invoices as oia
        left join current_field_values_salesforce as cfv
            on oia.account_id = cfv.account_id
    where
        cfv.account_id is null
        or oia.overdue_invoices_id != cfv.overdue_invoices_id
),

enrichment as (
    select
        account_id,
        organization_id,
        account_industry,
        hq_country_name_enriched,
        sub_region_enriched,
        region_enriched,
        num_employees_enriched,
        segment_enriched,
        hq_country_iso_2_enriched_source,
        hq_country_iso_2_enriched_sources_list,
        num_employees_enriched_source,
        num_employees_sources_list,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'hq_country_name_enriched', 'num_employees_enriched', 'account_industry',
            ]) }} as enrichment_id
    from {{ ref('int_client_intelligence_account') }}
),

enrichment_delta as (
    select e.*
    from
        enrichment as e
        left join current_field_values_salesforce as cfv
            on e.account_id = cfv.account_id
    where
        cfv.account_id is null
        or e.enrichment_id != cfv.enrichment_id
),

account_spine as ( -- Spine for all orgs that should be sent as part of the current push
    select account_id from organizations
    union distinct
    select account_id from survey_answers
    union distinct
    select account_id from crediting_windows_delta
    union distinct
    select account_id from overdue_invoices_delta
    union distinct
    select account_id from enrichment_delta
),

final as ( -- Final dataset to sync to Salesforce. Only include accounts which have either surveys or payments since last DAG run
    select
        -- IDs
        coalesce(o.organization_id, sa.organization_id, cwd.organization_id, oid.organization_id, ed.organization_id)::integer as organization_id,
        acs.account_id,

        -- Strings
        sa.deel_survey_answer_accounting,
        sa.deel_survey_free_text_accounting,
        sa.deel_survey_answer_payroll,
        sa.deel_survey_free_text_payroll,
        sa.deel_survey_answer_applicant_tracking,
        sa.deel_survey_free_text_applicant_tracking,
        sa.deel_survey_answer_hris,
        sa.deel_survey_free_text_hris,
        ed.account_industry,
        ed.hq_country_name_enriched,
        ed.sub_region_enriched,
        ed.region_enriched,
        ed.num_employees_enriched,
        ed.segment_enriched,
        ed.hq_country_iso_2_enriched_source,
        ed.hq_country_iso_2_enriched_sources_list,
        ed.num_employees_enriched_source,
        ed.num_employees_sources_list,

        -- Numerics
        oid.total_overdue_eor_work_invoices_usd,

        -- Dates
        o.first_prepaid_invoice_payment_date as deel_first_prepaid_invoice_payment_date,
        o.last_prepaid_invoice_payment_date as deel_last_prepaid_invoice_payment_date,
        cwd.deel_crediting_window_start_date,
        cwd.deel_crediting_window_end_date,
        cwd.deel_adjusted_crediting_window_end_date,
        oid.overdue_eor_invoice_expected_payment_date,

        -- Timestamps
        current_timestamp as updated_at
    from account_spine as acs
        left join organizations as o
            on acs.account_id = o.account_id
        left join survey_answers as sa
            on acs.account_id = sa.account_id
        left join crediting_windows_delta as cwd
            on acs.account_id = cwd.account_id
        left join overdue_invoices_delta as oid
            on acs.account_id = oid.account_id
        left join enrichment_delta as ed
            on acs.account_id = ed.account_id
    where acs.account_id is not null
)

select * from final
