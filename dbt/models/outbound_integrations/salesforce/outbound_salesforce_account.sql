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
            'adjusted_crediting_window_end_date', 'crediting_window_start_date_gp', 'crediting_window_end_date_gp',
            'crediting_window_start_date_deel_hr', 'crediting_window_end_date_deel_hr']) }} as crediting_dates_id,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'total_overdue_eor_work_invoices_usd',
            'overdue_eor_invoice_expected_payment_date']) }} as overdue_invoices_id,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'vendor_country', 'vendor_employees', 'vendor_industry',
            'account_type','annual_revenue_data_vendor','founded_year_data_vendor','total_funding_data_vendor',
        'last_funding_amount_data_vendor','last_funding_date_data_vendor','number_of_locations_data_vendor',
        'funding_round_data_vendor','ownership_type_data_vendor','employee_growth_year_1_data_vendor',
        'employee_growth_year_2_data_vendor','last_saas_revenue_date', 'unused_prepaid_credits_usd']) }} as enrichment_id
    from {{ ref('stg_salesforce_deel__accounts') }}
),

crediting_windows as ( -- crediting windows per account in admin
    select
        account_id,
        organization_id,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'crediting_window_start', 'crediting_window_end_original',
            'crediting_window_end', 'gp_crediting_window_start_date', 'gp_crediting_window_end_date',
            'deelhr_crediting_window_start_date', 'deelhr_crediting_window_end_date']) }} as crediting_dates_id,
        crediting_window_start as deel_crediting_window_start_date,
        crediting_window_end_original as deel_crediting_window_end_date,
        crediting_window_end as deel_adjusted_crediting_window_end_date,
        gp_crediting_window_start_date as deel_gp_crediting_window_start_date,
        gp_crediting_window_end_date as deel_gp_crediting_window_end_date,
        deelhr_crediting_window_start_date as deel_deelhr_crediting_window_start_date,
        deelhr_crediting_window_end_date as deel_deelhr_crediting_window_end_date
    from {{ ref('int_organization_sales_crediting_windows') }}
),

crediting_windows_delta as ( -- crediting windows that differ in admin vs Salesforce
    select
        cwa.account_id,
        cwa.organization_id,
        cwa.deel_crediting_window_start_date,
        cwa.deel_crediting_window_end_date,
        cwa.deel_adjusted_crediting_window_end_date,
        cwa.deel_gp_crediting_window_start_date,
        cwa.deel_gp_crediting_window_end_date,
        cwa.deel_deelhr_crediting_window_start_date,
        cwa.deel_deelhr_crediting_window_end_date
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
        initcap(account_type) as account_type,
        annual_revenue_enriched,
        year_founded_enriched,
        total_funding_amount_enriched,
        latest_funding_amount_enriched,
        latest_funding_date_enriched,
        number_of_locations_enriched,
        latest_funding_round_enriched,
        ownership_type_enriched,
        employee_growth_1_year_enriched,
        employee_growth_2_year_enriched,
        last_saas_revenue_date,
        pbc_balance_usd,
        {{ dbt_utils.generate_surrogate_key(['account_id', 'hq_country_name_enriched', 'num_employees_enriched',
            'account_industry', 'initcap(account_type)','annual_revenue_enriched','year_founded_enriched',
            'total_funding_amount_enriched','latest_funding_amount_enriched','latest_funding_date_enriched',
            'number_of_locations_enriched','latest_funding_round_enriched','ownership_type_enriched',
            'employee_growth_1_year_enriched','employee_growth_2_year_enriched', 'last_saas_revenue_date', 'pbc_balance_usd'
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
    select account_id from crediting_windows_delta
    union distinct
    select account_id from overdue_invoices_delta
    union distinct
    select account_id from enrichment_delta
),

final as (
    select
        -- IDs
        coalesce(o.organization_id, cwd.organization_id, oid.organization_id, ed.organization_id)::integer as organization_id,
        acs.account_id,

        -- Strings
        null as deel_survey_answer_accounting,
        null as deel_survey_free_text_accounting,
        null as deel_survey_answer_payroll,
        null as deel_survey_free_text_payroll,
        null as deel_survey_answer_applicant_tracking,
        null as deel_survey_free_text_applicant_tracking,
        null as deel_survey_answer_hris,
        null as deel_survey_free_text_hris,
        ed.account_industry,
        case --fix for encoding in Salesforce
            when ed.hq_country_name_enriched = 'Réunion' then 'Reunion'
            when ed.hq_country_name_enriched = 'Åland Islands' then 'Aland Islands'
            when ed.hq_country_name_enriched = 'Curaçao' then 'Curacao'
            when ed.hq_country_name_enriched = 'Saint Barthélemy' then 'Saint Barthelemy'
            else ed.hq_country_name_enriched
        end as hq_country_name_enriched,
        ed.sub_region_enriched,
        ed.region_enriched,
        ed.num_employees_enriched,
        ed.segment_enriched,
        ed.hq_country_iso_2_enriched_source,
        ed.hq_country_iso_2_enriched_sources_list,
        ed.num_employees_enriched_source,
        ed.num_employees_sources_list,
        ed.account_type,
        ed.latest_funding_round_enriched,
        ed.ownership_type_enriched,
        ed.last_saas_revenue_date,

        -- Numerics
        oid.total_overdue_eor_work_invoices_usd,
        ed.annual_revenue_enriched,
        ed.year_founded_enriched,
        ed.total_funding_amount_enriched,
        ed.latest_funding_amount_enriched,
        ed.number_of_locations_enriched,
        ed.employee_growth_1_year_enriched,
        ed.employee_growth_2_year_enriched,
        ed.pbc_balance_usd,

        -- Dates
        o.first_prepaid_invoice_payment_date as deel_first_prepaid_invoice_payment_date,
        o.last_prepaid_invoice_payment_date as deel_last_prepaid_invoice_payment_date,
        cwd.deel_crediting_window_start_date,
        cwd.deel_crediting_window_end_date,
        cwd.deel_adjusted_crediting_window_end_date,
        cwd.deel_gp_crediting_window_start_date,
        cwd.deel_gp_crediting_window_end_date,
        cwd.deel_deelhr_crediting_window_start_date,
        cwd.deel_deelhr_crediting_window_end_date,
        oid.overdue_eor_invoice_expected_payment_date,
        ed.latest_funding_date_enriched,

        -- Timestamps
        current_timestamp as updated_at

    from account_spine as acs
        left join organizations as o
            on acs.account_id = o.account_id
        left join crediting_windows as cwd
            on acs.account_id = cwd.account_id
        left join overdue_invoices as oid
            on acs.account_id = oid.account_id
        left join enrichment as ed
            on acs.account_id = ed.account_id
    where acs.account_id is not null
)

select * from final
