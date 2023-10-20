{% snapshot vitally_users_history %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'dbt_vitally',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    unique_key = 'user_key',
    strategy = 'check',
    check_cols = 'all',
    post_hook = ["delete from {{this}} where dbt_valid_to < date_trunc(hour, current_timestamp) - interval '24 hour'",
                "update {{ this }} t set t.deleted_at = current_timestamp where t.deleted_at is null and not exists (select 1 from {{ ref('dim_profile') }} o where o.profile_id = t.profile_id)",
                "update {{ this }} t set t.deleted_at = current_timestamp where t.deleted_at is null and t.vitally_accounts_id is not null and not exists (select 1 from {{ ref('dim_organization') }} o where o.organization_id = t.vitally_accounts_id)"
                ]  )
}}

-- Note: The post hook in the model configuration will filter to only keep current records or changes with the last 3 hours.

-- Description: snapshot for vitally aggregation. This is used to feed all active records to the vitally outbound integrations.
-- We create snapshots for the ability to track field changes. This timestamp is used to create an incremental refresh within vitally.

    with active_contract_stats as (
        select
            client_profile_id as profile_id,
            organization_id,
            'client' as user_type,
            count(distinct contract_id) as count_total_contracts_active,
            count(distinct case when contract_type_main = 'eor' then contract_oid end) as count_eor_contracts_active,
            count(distinct case when contract_type_group = 'milestone' then contract_oid end) as count_milestone_contracts_active,
            count(distinct case when contract_type_group = 'fixed' then contract_oid end) as count_fixed_contracts_active,
            count(distinct case when contract_type_group = 'payg' then contract_oid end) as count_payg_contracts_active,
            count(distinct case when contract_type_main = 'ic' and is_shielded then contract_oid end) as count_shielded_contracts_active
        from {{ ref('all_contracts_activity') }}
        where
            to_char(date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
            and is_month_last_day_or_now = 1
        group by 1, 2, 3

        union all
        select
            contractor_id,
            organization_id,
            'contractor' as user_type,
            count_total_contracts_active,
            count_eor_contracts_active,
            count_milestone_contracts_active,
            count_fixed_contracts_active,
            count_payg_contracts_active,
            count_active_shielded_contracts as count_shielded_contracts_active
        from {{ ref('fact_contractor_activity') }}
        where
            to_char(day, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
            and is_month_last_day_or_now = 1
    ),

    other_contract_statuses as (
        select
            client_profile_id as profile_id,
            organization_id,
            'client' as user_type,
            sum(iff(status = 'new', 1, 0)) as count_new_contracts,
            sum(iff(status = 'waiting_for_client_sign', 1, 0)) as count_waiting_for_client_sign_contracts,
            sum(iff(status = 'waiting_for_contractor_sign', 1, 0)) as count_waiting_for_contractor_sign_contracts,
            sum(iff(status = 'waiting_for_employee_sign', 1, 0)) as count_waiting_for_employee_sign_contracts
        from {{ ref('fact_contracts') }}
        group by 1, 2

        union all
        select
            contractor_profile_id,
            organization_id,
            'contractor' as user_type,
            sum(iff(status = 'new', 1, 0)) as count_new_contracts,
            sum(iff(status = 'waiting_for_client_sign', 1, 0)) as count_waiting_for_client_sign_contracts,
            sum(iff(status = 'waiting_for_contractor_sign', 1, 0)) as count_waiting_for_contractor_sign_contracts,
            sum(iff(status = 'waiting_for_employee_sign', 1, 0)) as count_waiting_for_employee_sign_contracts
        from {{ ref('fact_contracts') }}
        group by 1, 2
    ),

    current_revenue_stats as ( -- pull in latest month for running total revenues
        select *
        from {{ ref('client_revenues_monthly') }}
        where is_latest_month = true
    ),

    previous_month_revenue_comparison as ( -- pull in previous month for comparison revenue values
        select *
        from {{ ref('client_revenues_monthly') }}
        where month_date = date_trunc(month, current_date) - interval '1 Month'
    ),

    invoice_report_profile as (
        select *
        from {{ ref('int_invoice_report_profile') }}
    ),

    int_csat_typeform_profile_latest as (
        select *
        from {{ ref('int_csat_typeform_profile_latest') }}
    ),

    users as (
        select
            profile.profile_id,
            profile.last_sf_contact_id,
            profile.profile_type as user_type,
            coalesce(base_profile_organization_mapping.organization_id, profile.last_organization_id) as organization_id,
            profile.created_at,
            profile.email,
            profile.domain,
            profile.domain_type,
            profile.name,
            profile.country,
            profile.last_paid_invoice,
            profile.last_saas_revenue_date,
            profile.is_churn,
            profile.last_login,
            true as is_active
        from
            {{ ref('dim_profile') }} as profile
            left join {{ ref('base_profile_organization_mapping') }} as base_profile_organization_mapping -- This could be an inner join to remove internal orgs
                on
                    profile.profile_id = base_profile_organization_mapping.profile_id
                    and profile.profile_type = base_profile_organization_mapping.profile_type
        where profile.profile_type = 'client'

        union all
        select
            profile.profile_id,
            profile.last_sf_contact_id,
            profile.profile_type as user_type,
            base_profile_organization_contract_mapping.organization_id,
            profile.created_at,
            profile.email,
            profile.domain,
            profile.domain_type,
            profile.name,
            profile.country,
            null as last_paid_invoice,
            null as last_saas_revenue_date,
            null as is_churn,
            null as last_login,
            boolor_agg(
                iff(
                    exists (
                        select 1
                        from {{ ref('fact_contracts') }} as contracts
                        where
                            contracts.is_contract_currently_active_now = true
                            and contracts.contract_id = base_profile_organization_contract_mapping.contract_id
                    ),
                    true,
                    false
                )
            ) as is_active

        from
            {{ ref('dim_profile') }} as profile
            left join {{ ref('base_profile_organization_contract_mapping') }} as base_profile_organization_contract_mapping -- This could be an inner join to remove internal orgs
                on
                    profile.profile_id = base_profile_organization_contract_mapping.profile_id
                    and profile.profile_type = base_profile_organization_contract_mapping.profile_type
        where
            profile.profile_type = 'contractor'
            and not exists (
                select 1
                from {{ ref('fact_eor_contracts') }} as eor_contracts
                    left join {{ ref('dim_eors') }} as dim_eors
                        on eor_contracts.eor_id = dim_eors.eor_id
                where dim_eors.eor_profile_id = profile.profile_id
            )
        group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14

        union all
        select
            eor_contracts.employee_profile_id as profile_id,
            null as last_sf_contact_id,
            'eor' as user_type,
            client.organization_id,
            profile.created_at,
            profile.email,
            profile.domain,
            profile.domain_type,
            profile.name,
            profile.country,
            null as last_paid_invoice,
            null as last_saas_revenue_date,
            null as is_churn,
            null as last_login,
            boolor_agg(client.is_contract_currently_active_now) as is_active
        from
            {{ ref('fact_eor_contracts') }} as eor_contracts
            inner join {{ ref('fact_contracts') }} as client
                on eor_contracts.contract_id = client.contract_id
            inner join {{ ref('dim_profile') }} as profile
                on
                    eor_contracts.employee_profile_id = profile.profile_id
                    and profile.profile_type = 'contractor'
        group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14
    )

    select
        {{ dbt_utils.surrogate_key(['u.profile_id','u.organization_id','u.user_type']) }} as user_key,
        u.profile_id,
        u.last_sf_contact_id,
        u.user_type,
        u.organization_id as vitally_accounts_id,
        org.name as account_name,
        u.created_at,
        u.email,
        u.domain,
        u.domain_type,
        u.name,
        u.country as country_code,
        u.last_paid_invoice,
        u.last_saas_revenue_date,
        case
            when u.is_churn = true then 'Churned'
            when u.is_churn = false then 'Not churned'
        end as status,
        u.last_login,

        -- CSAT TYPEFORM
        cctpl.csm_rating,
        cctpl.obm_rating,
        cctpl.oboarding_rating,
        cctpl.team_rating,
        cctpl.platform_rating,
        cctpl.last_csm_csat_submitted_at,
        cctpl.last_obm_csat_submitted_at,
        cctpl.last_scale_csat_submitted_at,

        -- CONTRACT STATS - in progress
        acs.count_total_contracts_active,
        acs.count_eor_contracts_active,
        acs.count_milestone_contracts_active,
        acs.count_fixed_contracts_active,
        acs.count_payg_contracts_active,
        acs.count_shielded_contracts_active,
        -- CONTRACT STATS - other statuses
        ocs.count_new_contracts,
        ocs.count_waiting_for_client_sign_contracts,
        ocs.count_waiting_for_contractor_sign_contracts,
        ocs.count_waiting_for_employee_sign_contracts,

        -- METRICS FROM REVENUE
        coalesce(pmrc.mrr_in_usd, 0) as mrr,
        coalesce(pmrc.eor_mrr_in_usd, 0) as eor_mrr,
        coalesce(pmrc.fixed_mrr_in_usd + pmrc.milestone_mrr_in_usd + pmrc.payg_mrr_in_usd, 0) as contractor_mrr,
        coalesce(pmrc.shield_mrr_in_usd, 0) as shield_mrr,
        coalesce(pmrc.other_mrr_in_usd, 0) as other_mrr,

        round(cmrs.total_revenue_in_usd, 2) as total_revenue,
        round(cmrs.total_eor_revenue_in_usd, 2) as total_eor_revenue,
        round(cmrs.total_contractor_revenue_in_usd, 2) as total_contractor_revenue,
        round(cmrs.total_shield_revenue_in_usd, 2) as total_shield_revenue,
        round(cmrs.total_other_revenue_in_usd, 2) as total_other_revenue,

        -- INVOICES
        irp.min_eor_overdue_start as min_eor_outstanding_start,
        datediff(day, cast(irp.min_eor_overdue_start as date), current_date) as count_days_eor_outstanding,
        irp.count_eor_overdue_invoices as count_eor_outstanding_invoices,
        irp.usd_amount_eor_overdue_invoices as total_invoice_amount_usd_eor_outstanding_invoices,
        irp.min_overdue_start as min_outstanding_start,
        datediff(day, cast(irp.min_overdue_start as date), current_date) as count_days_outstanding,
        irp.count_overdue_invoices as count_outstanding_invoices,
        irp.usd_amount_overdue_invoices as total_invoice_amount_usd_outstanding_invoices,
        irp.min_pending_start,
        datediff(day, cast(irp.min_pending_start as date), current_date) as count_days_pending,
        irp.count_pending_invoices,
        irp.usd_amount_pending_invoices,
        irp.min_processing_start,
        datediff(day, cast(irp.min_processing_start as date), current_date) as count_days_processing,
        irp.count_processing_invoices,
        irp.usd_amount_processing_invoices,
        u.is_active,
        null::timestamp as deleted_at -- noqa: L067

    from
        users as u
        left join {{ ref('dim_organization') }} as org
            on u.organization_id = org.organization_id
        left join {{ ref('base_profile_organization_mapping') }} as bpom
            on
                u.profile_id = bpom.profile_id
                and u.organization_id = bpom.organization_id
                and bpom.profile_type = 'client'
        left join active_contract_stats as acs
            on
                u.profile_id = acs.profile_id
                and u.user_type = acs.user_type
                and u.organization_id = acs.organization_id
        left join other_contract_statuses as ocs
            on
                u.profile_id = ocs.profile_id
                and u.user_type = ocs.user_type
                and u.organization_id = ocs.organization_id
        left join current_revenue_stats as cmrs
            on
                u.profile_id = cmrs.profile_id
                and u.organization_id = cmrs.organization_id
        left join previous_month_revenue_comparison as pmrc
            on
                u.profile_id = pmrc.profile_id
                and u.organization_id = pmrc.organization_id
        left join invoice_report_profile as irp
            on
                u.profile_id = irp.profile_id
                and u.organization_id = irp.organization_id
                and u.user_type = 'client'
        left join int_csat_typeform_profile_latest as cctpl
            on
                u.profile_id = cctpl.profile_id
                and u.organization_id = cctpl.organization_id

{% endsnapshot %}
