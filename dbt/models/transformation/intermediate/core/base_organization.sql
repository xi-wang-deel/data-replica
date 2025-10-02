-- base_organization.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly']
) }}

--------- First Date CTEs --------------- todo: move this logic to transformation, blocked by lack contracts int_ file with organization
with base_invoices as (
    {{ dbt_utils.union_relations([ ref('int_child_invoices'),ref('int_payment_statements') ]) }} --noqa
),

invoice_atts as (
    select
        i.organization_id,
        i.parent_invoice_id,
        i.invoice_id,
        i.team_id,
        i.type,
        i.status,
        i.is_paid,
        i.is_parent_invoice,
        i.paid_at,
        i.created_at,
        i.due_date,
        atts.product_category
    from base_invoices as i
        left join {{ ref('int_invoice_attributes') }} as atts
            on i.invoice_id = atts.invoice_id
),

first_date_for_organization_profiles_input as ( -- noqa: PRS
    select
        base_team.organization_id,
        min(public_profile.created_at) as first_profile_date
    from
        {{ ref('base_team') }} as base_team
        inner join {{ ref('stg_deel_public__team_profiles') }} as team_profiles
            on base_team.team_id = team_profiles.team_id
        inner join {{ ref('stg_deel_public__profile') }} as public_profile
            on team_profiles.profile_id = public_profile.profile_id
    where
        public_profile.created_at is not null
    group by 1
),

first_date_for_organization_contracts_input as (
    select
        coalesce(bt.organization_id, eo.organization_id) as organization_id,
        min(c.created_at) as first_contract_created_at,
        min(c.activated_at) as first_contract_activated_at
    from
        {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('base_team') }} as bt
            on c.team_id = bt.team_id
        left join {{ ref('int_eor_contract_org_referential') }} as eo
            on c.contract_id = eo.employee_contract_id
    where
        c.created_at is not null
    group by 1
),

first_date_for_organization_invoices_input as (
    select
        t.organization_id,
        min(i.created_at) as first_invoice_date,
        min(iff(i.product_category = 'EOR', i.due_date, null)) as first_eor_invoice_due_date
    from
        {{ ref('base_team') }} as t
        inner join invoice_atts as i
            on t.team_id = i.team_id
    where
        i.created_at is not null
    group by 1
),

first_date_for_organization as (
    select
        base_team.organization_id,
        min(
            least(
                coalesce(base_team.created_at, '2999-12-31'),
                coalesce(fdop.first_profile_date, '2999-12-31'),
                coalesce(fdoc.first_contract_created_at, '2999-12-31'),
                coalesce(fdoi.first_invoice_date, '2999-12-31')
            )
        ) as first_org_date,
        min(fdoi.first_eor_invoice_due_date) as first_eor_invoice_due_date
    from
        {{ ref('base_team') }} as base_team
        left join first_date_for_organization_profiles_input as fdop
            on base_team.organization_id = fdop.organization_id
        left join first_date_for_organization_contracts_input as fdoc
            on base_team.organization_id = fdoc.organization_id
        left join first_date_for_organization_invoices_input as fdoi
            on base_team.organization_id = fdoi.organization_id
    group by 1
    having first_org_date is not null
    order by 1 desc
),

organization_slack_settings as (
    select
        organization_id,
        slack_channel_id,
        slack_channel_name,
        slack_node,
        is_support_enabled
    from {{ ref('stg_deel_public__organization_slack_settings') }}
),

org_admins as (
    select
        organization_id,
        listagg(distinct email, ', ') within group (order by email) as organization_admin_emails,
        listagg(distinct user_id, ', ') within group (order by user_id) as organization_admin_user_ids
    from {{ ref('int_organization_profiles') }}
    where role = 'ORGANIZATION_ADMIN'
    group by 1
),

org_team_managers as (
    select
        organization_id,
        listagg(distinct email, ', ') within group (order by email) as team_manager_emails
    from {{ ref('int_team_profiles') }}
    group by 1
),

active_organization_payment_terms as (
    select
        organization_id,
        organization_payment_terms_id,
        created_at as netx_terms_created_at,
        netx_description,
        netx_type,
        netx_status,
        netx_days_until_payment_due,
        netx_fee
    from {{ ref('stg_deel_public__organization_payment_terms') }}
    where netx_status = 'ACTIVE'
),

legal_entities_per_org as (
    select
        le.organization_id,
        count(distinct le.legal_entity_id) as count_entities,
        count(distinct cdd.legal_entity_id) as count_cdd_entities,
        count(distinct case when cdd.is_approved then cdd.legal_entity_id end) as count_cdd_approved_entities
    from
        {{ ref('stg_deel_public__legal_entities') }} as le
        left join {{ ref('int_cdd_core') }} as cdd
            on le.legal_entity_id = cdd.legal_entity_id
    group by 1
),

legal_entities_active_contracts as (
    select
        teams.legal_entity_id, --this is pointing at source, should be base_team
        count(distinct contract_activity.contract_oid) as active_contracts
    from
        {{ ref('int_contract_milestone_dates') }} as contract_activity
        left join {{ ref('stg_deel_public__contract') }} as contracts
            on contract_activity.contract_oid = contracts.contract_oid
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on contracts.team_id = teams.team_id
    where
        contracts.team_id is not null
        and contract_activity.is_active_now = true
    group by 1
    order by 2 desc
),

organization_country_from_legal_entity_temp1 as (
    select
        le.legal_entity_id,
        le.organization_id,
        le.country_code,
        le.province,
        le.city,
        count(*) as cnt,
        coalesce(sum(leac.active_contracts), 0) as active_contracts
    from {{ ref('stg_deel_public__legal_entities') }} as le
        left join legal_entities_active_contracts as leac
            on le.legal_entity_id = leac.legal_entity_id
    where le.country_code is not null
    group by all
),

organization_country_from_legal_entity as (
    select
        organization_id,
        country_code,
        province,
        city
    from
        organization_country_from_legal_entity_temp1
    qualify
        row_number() over (
            partition by
                organization_id
            order by active_contracts desc, cnt desc, legal_entity_id desc
        ) = 1
),

poc_assigned as ( -- officially set POCs
    select
        pocs.organization_id,
        profile.first_name as poc_first_name,
        profile.last_name as poc_last_name,
        coalesce(profile.email, pocs.poc_email) as poc_email,
        profile.phone_number as poc_phone_number,
        profile.profile_id as poc_profile_id
    from {{ ref('stg_deel_public__organization_main_pocs') }} as pocs
        left join {{ ref('stg_deel_public__profile') }} as profile
            on pocs.profile_id = profile.profile_id
    -- for organizations that have multiple PoCs, we only want the first one
    qualify row_number() over (partition by organization_id order by pocs.profile_id asc) = 1 -- noqa
),

poc_list as ( -- officially set POCs, list of all company POCs
    select
        pocs.organization_id,
        listagg(distinct profile.email, ', ') within group (order by profile.email) as poc_emails_list,
        listagg(distinct profile.first_name || ' ' || profile.last_name, ', ') within group (
            order by profile.first_name || ' ' || profile.last_name
        ) as poc_full_names_list
    from {{ ref('stg_deel_public__organization_main_pocs') }} as pocs
        left join {{ ref('stg_deel_public__profile') }} as profile
            on pocs.profile_id = profile.profile_id
    group by 1
),

poc_default as ( -- if no POC is assigned, use the organization admin
    select
        org_profiles.organization_id,
        profile.first_name as poc_first_name,
        profile.last_name as poc_last_name,
        profile.email as poc_email,
        profile.phone_number as poc_phone_number,
        profile.profile_id as poc_profile_id
    from {{ ref('stg_deel_public__organization_profiles') }} as org_profiles
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on
                org_profiles.profile_id = profile.profile_id
                and profile.archived_at is null
    -- only consider organization admins
    where org_profiles.role_id = -2
    -- for organizations that have multiple admins, we only want the first one
    qualify row_number() over (partition by org_profiles.organization_id order by org_profiles.profile_id asc) = 1 -- noqa
),

poc_aggregated as ( -- combine the assigned and default POCs, preferring the assigned ones
    select
        poc_default.organization_id,
        coalesce(poc_assigned.poc_email, poc_default.poc_email) as poc_email,
        coalesce(poc_assigned.poc_first_name, poc_default.poc_first_name) as poc_first_name,
        coalesce(poc_assigned.poc_last_name, poc_default.poc_last_name) as poc_last_name,
        coalesce(poc_assigned.poc_phone_number, poc_default.poc_phone_number) as poc_phone_number,
        coalesce(poc_assigned.poc_profile_id, poc_default.poc_profile_id) as poc_profile_id,
        poc_list.poc_emails_list,
        poc_list.poc_full_names_list
    from poc_default
        left join poc_assigned
            on poc_default.organization_id = poc_assigned.organization_id
        left join poc_list
            on poc_assigned.organization_id = poc_list.organization_id
),

revenue_dates_per_org as ( -- Defines the first ever revenue and the latest SaaS revenue dates per Org
    select
        rb.organization_id,
        min(rb.revenue_date) as min_revenue_date,
        max(iff(rs.is_saas, rb.revenue_date, null)) as last_saas_revenue_date
    from {{ ref('fact_revenues_base') }} as rb
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on rb.revenue_stream_id = rs.revenue_stream_id
    group by 1
),

churn_input as ( -- Defines if org is churned in the current month
    select
        organization_id,
        saas_revenue_activity_type in ('churn', 'churned') as is_churn
    from {{ ref('int_retention_organization_monthly') }}
    where
        reporting_month = date_trunc('month', current_date)
),

last_churn_month as ( -- Gets the the month which each org churned for the latest time
    select
        organization_id,
        max(reporting_month) as max_churn_month
    from {{ ref('int_retention_organization_monthly') }}
    where
        reporting_month < date_trunc(month, current_date())
        and saas_revenue_activity_type = 'churn'
    group by 1
),

org_churn_prediction as (
    select
        organization_id,
        churn_predicted_probability,
        predicted_at
    from {{ ref('stg_data_science_deel__org_churn_prediction') }}
    where
        analysed_month = date_trunc(month, current_date()) - interval '1 month'
),

ticket_sentiment_indicator as (
    select
        organization_id,
        avg(ai_sentiment) as average_ticket_sentiment
    from {{ ref('zd_tickets_org_mapping') }}
    where created_at >= current_date() - interval '3 months'
    group by 1
),

api_usage as (
    select distinct organization_id
    from {{ ref('int_api_logs_unioned') }}
),

tier_four_release_tag as (
    select distinct entity_tags.organization_id
    from
        {{ ref('stg_deel_public__entity_tags') }} as entity_tags
        inner join {{ ref('stg_deel_public__tags') }} as public_tags
            on entity_tags.tag_id = public_tags.id
    where
        public_tags.name = 'Deel HR onboarding - 10% release'
),

auto_billing_enabled as (
    select
        organization_id,
        min(created_at) as auto_billing_first_enabled_at,
        max(created_at) as auto_billing_last_enabled_at,
        max(disabled_at) as auto_billing_last_disabled_at,
        coalesce(
            ((max(created_at) > max(disabled_at)) or (max(disabled_at) is null))
            and max(created_at) is not null,
            false
        ) as is_auto_billing_enabled,
        min(iff(payment_method_type = 'pull', created_at, null)) as autopay_first_enabled_at,
        max(iff(payment_method_type = 'pull', created_at, null)) as autopay_last_enabled_at,
        max(iff(payment_method_type = 'pull', disabled_at, null)) as autopay_last_disabled_at,
        coalesce(
            (
                (
                    max(iff(payment_method_type = 'pull', created_at, null))
                    > max(iff(payment_method_type = 'pull', disabled_at, null))
                )
                or (
                    max(iff(payment_method_type = 'pull', disabled_at, null)) is null
                )
            )
            and max(iff(payment_method_type = 'pull', created_at, null)) is not null,
            false
        ) as is_autopay_enabled
    from
        {{ ref('int_auto_billing_configurations') }}
    where
        organization_id is not null
    group by all
),

first_and_last_paid_invoice_per_org as (
    select
        coalesce(dt.organization_id, ins.organization_id) as organization_id,
        min(
            iff(
                ins.is_paid = true and ins.type in (
                    'EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'GP_DEPOSIT_STATEMENT'
                ),
                ins.paid_at,
                null
            )
        )::date
            as first_deposit_date,
        min(
            iff(ins.is_paid = true and ins.type = 'PAYMENT', ins.paid_at, null)
        )::date as first_payment_date,
        max(
            iff(ins.is_paid = true and ins.type = 'PAYMENT', ins.paid_at, null)
        )::date as last_payment_date,
        min(
            iff(ins.is_paid = true and ins.type = 'PREPAID_BILLING_FUNDING_STATEMENT', ins.paid_at, null)
        )::date as first_prepaid_invoice_payment_date,
        max(
            iff(ins.is_paid = true and ins.type = 'PREPAID_BILLING_FUNDING_STATEMENT', ins.paid_at, null)
        )::date as last_prepaid_invoice_payment_date,
        max(
            iff(ins.is_paid = true and ins.type in ('PAYMENT', 'EOR_DEPOSIT', 'GP_DEPOSIT_STATEMENT', 'SHIELD_DEPOSIT'), ins.paid_at, null)
        )::date as last_payment_date_including_deposits,
        min(ins.due_date) as first_due_date,
        min(iff(ins.status not in ('cancelled', 'skipped'), ins.created_at, null)) as first_real_invoice_created_at
    from invoice_atts as ins
        left join {{ ref('stg_deel_public__teams') }} as dt
            on ins.team_id = dt.team_id
    group by 1
),

org_invoice_rank as (
    select
        i.organization_id,
        i.invoice_id,
        ia.is_paid_on_time
    from {{ ref('int_child_invoices') }} as i
        left join {{ ref('int_invoice_attributes') }} as ia
            on i.invoice_id = ia.invoice_id
    where
        i.due_date is not null
        and i.type not ilike 'payment_processing_fee'
        and i.due_date <= current_date()
    qualify rank() over (partition by i.organization_id order by i.due_date asc) = 1
),

-- we get the list of orgs that had at least 1 invoice paid late in their first batch of invoices
org_has_first_invoices_not_paid_on_time as (
    select distinct organization_id
    from org_invoice_rank
    where
        -- invoices paid after they were due
        is_paid_on_time = false
),

ea_redlining_enabled_date as (
    select
        organization_id,
        min(updated_at) as ea_redlining_enabled_date
    from
        {{ ref('organizations_snapshot') }}
    where is_ea_redlining_allowed = true
    group by 1
),

msa_first_client_signature_date as (
    select
        base_team.organization_id,
        min(a.client_signed_at) as msa_client_first_signature_timestamp
    from {{ ref('stg_deel_public_eor__eor_addons') }} as a
        left join {{ ref('base_team') }}
            on a.client_team_id = base_team.team_id
    where
        a.addon_type = 'MSA'
        and a.client_signed_at is not null
        and a.deel_signed_at is not null
    group by 1
),

-- Number of workers that has equity grant
equity_by_org as (
    select
        eg.organization_id,
        count(distinct eg.equity_grant_profile_id) as count_equities,
        count(distinct egp.hris_profile_id) as count_profiles_w_equity,
        coalesce(count(distinct eg.equity_grant_id) > 1, false) as has_equity,
        min(eg.created_at) as first_equity_at
    from {{ ref('stg_deel_public__equity_grants') }} as eg
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on eg.equity_grant_profile_id = egp.equity_grant_profile_id
    where eg.archived_at is null
    group by 1
),

trading_companies as (
    select distinct organization_id
    from {{ ref('stg_deel_public__entity_tags') }}
    where
        tag_id = 799 --tag responsible to flag trading companies
        and organization_id is not null
),

org_custom_documents as (
    select
        organization_id,
        count(distinct worker_document_requirement_id) as num_custom_documents
    from
        {{ ref('int_worker_document_requirements_templates') }}
    group by
        1
),

client_payment_settings as (
    select
        organization_uuid,
        late_payment_fee
    from {{ ref('stg_deel_client_payments__client_payment_settings') }}
),

verification_letter_settings as (
    select
        organization_id,
        boolor_agg(enabled) as enabled
    from {{ ref('stg_deel_public__verification_letter_organization_settings') }}
    group by 1
),

products_of_interest as (
    select
        organization_id,
        iff(count(case when product_name = 'EMPLOYER_OF_RECORD' then product_name end) = 1, true, false) as has_eor_interest,
        iff(count(case when product_name = 'CONTRACTOR_MANAGEMENT' then product_name end) = 1, true, false) as has_ic_interest,
        iff(count(case when product_name = 'DEEL_HR' then product_name end) = 1, true, false) as has_deel_hr_interest,
        iff(count(case when product_name = 'GLOBAL_PAYROLL' then product_name end) = 1, true, false) as has_gp_interest,
        iff(count(case when product_name = 'DEEL_ENGAGE' then product_name end) = 1, true, false) as has_engage_interest,
        iff(count(case when product_name = 'PEO' then product_name end) = 1, true, false) as has_peo_interest
    from {{ ref('stg_deel_public__organization_products_of_interests') }}
    group by
        1
),

insights_org_min_timestamp as (
    select
        organization_id,
        min(created_at) as initial_chat_timestamp
    from {{ ref( 'stg_deel_wiki__conversations' ) }}
    group by 1
),

active_integrations as (
    select
        organization_id,
        listagg(type, '; ') as enabled_integrations
    from {{ ref('stg_deel_hr__integrations') }}
    where status = 'ready'
    group by 1

),

daily_digest_active as (
    select
        organiz.organization_id,
        coalesce(settings.is_active, iff(right(organiz.organization_id, 2) < 50, true, false)) as is_daily_digest_active
    from
        {{ ref('stg_deel_public__organizations') }} as organiz
        left join {{ ref('stg_deel_public__daily_digest_email_settings') }} as settings
            on organiz.organization_id = settings.organization_id
),

engage_active_apps as (
    select
        organization_id,
        max(iff(plugin_type = 'platform_plugins', billing_plugins_enabled, null)) as platform_plugins_enabled,
        max(iff(plugin_type = 'platform_plugins', billing_status_changed_at, null)) as platform_billing_status_changed_at,
        listagg(distinct app_name, ', ') within group (order by app_name) as engage_apps_active_list
    from {{ ref('int_deel_hr_plugin_connections') }}
    where is_app_active = true and is_current_record = true
    group by 1
),

org_credit_window as ( --This CTE will group by month the first and last payment made for a given org. The lag will show the last payment of the previous month
    select
        organization_id,
        crediting_window_start,
        crediting_window_end,
        crediting_window_end_original
    from {{ ref('int_organization_sales_crediting_windows') }}

),

credit_control_actions as (
    select
        organization_id,
        has_blocked_withdrawals_from_balance,
        is_written_off,
        is_eor_contract_onboarding_blocked,
        is_increasing_eor_spending_blocked,
        is_gp_deposit_refunds_blocked
    from {{ ref('stg_deel_credit_control__credit_control_actions') }}
),

credit_control_settings as (
    select
        le.organization_id,
        max(ccs.has_gp_early_payouts_allowed) as has_entities_w_gp_early_payouts_allowed,
        max(ccs.has_gp_notifications_enabled) as has_entities_w_gp_notifications_enabled,
        max(ccs.has_eor_early_payouts_allowed) as has_entities_w_eor_early_payouts_allowed,
        max(ccs.has_eor_notifications_enabled) as has_entities_w_eor_notifications_enabled
    from {{ ref('stg_deel_credit_control__credit_control_settings') }} as ccs
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on ccs.legal_entity_id = le.legal_entity_id
    group by 1
),

credit_contol_tags as (
    select
        entities.organization_id,
        listagg(distinct tags.tag_label, ', ') within group (order by tags.tag_label) as credit_control_tags_list,
        min(coalesce(simplified_tags.simplified_status, 'Unknown')) as simplified_credit_control_tag
    from {{ ref('stg_deel_credit_control__credit_control_tags') }} as tags
        left join {{ ref('stg_deel_credit_control__entity_credit_control_tags') }} as entities
            on tags.tag_id = entities.tag_id
        left join {{ ref('stg_deel_credit_control__simplified_credit_control_tags') }} as simplified_tags
            on simplified_tags.tag_label = tags.tag_label
    group by all
),

credit_scores as ( --cte to check when the org got first credit score from third parties
    select
        organization_id,
        min(created_at) as first_credit_score_created_at
    from {{ ref('stg_deel_credit_control__entity_credit_profiles') }}
    where organization_id is not null
    group by all
),

usp_enablement as (
    select
        organization_id,
        min(usp_enabled_at) as usp_enabled_at
    from {{ ref('int_payroll_entities_enriched') }}
    group by 1
),

csm_journey_gainsight as (
    select distinct
        organization_id,
        gs_company_id,
        csm_journey,
        collections_handover_reason,
        key_client_tier_exception
    from {{ ref('stg_gainsight_deel__company') }}
),

int_csm_segment as (
    select
        organization_id,
        csm_segment,
        expected_csm_client_segment
    from {{ ref('int_csm_segment') }}
),

org_hrx_assignments as ( -- This CTE gets the HRX managers assigned to each org for PEO.
    select
        organization_id,
        max(assigned_user_id) as peo_hrx_manager_id,
        max(assigned_full_name) as peo_hrx_manager_full_name,
        max(assigned_email) as peo_hrx_manager_email
    from {{ ref('int_organization_assignments') }}
    where assignment_area = 'PEO'
    group by 1 -- taking max to ensure uniqueness per org. we have a test on the int model to warn if more then one assignee is created per region per org.
),

bgc_orgs as (
    select
        bga.organization_id,
        boolor_agg(bgc.organization_id is not null) as org_request_bgc
    from
        {{ ref('stg_deel_verifications__background_check_accounts') }} as bga
        left join {{ ref('stg_deel_verifications__background_checks') }} as bgc
            on bga.organization_id = bgc.organization_id
    group by 1
),

line_item_approval as (
    select
        io.organization_id,
        iff(ap.approval_policy_name ilike '%default payment items%', 'default', 'custom') as line_item_approval_policy_type
    from {{ ref('stg_deel_public__ic_organization_settings') }} as io
        left join {{ ref('stg_deel_public__approval_policies') }} as ap
            on io.approval_policy_id = ap.approval_policy_id
    where ap.approval_policy_domain = 'payment_items'
),

earned_wage_access_orgs as (
    select
        ewa_organizations_id,
        status,
        created_at as ewa_activated_at
    from {{ ref('stg_deel_earned_wage_access__organizations') }}
),

approval_policies_contract_creation as (
    select
        organization_id,
        boolor_agg(approval_policy_domain = 'contracts_approval') as has_contract_creation_approval_policy
    from {{ ref('stg_deel_public__approval_policies') }}
    group by all
),

mandatory_overdue_fees_setting as (
    select
        organization_id,
        created_at as mandatory_overdue_fee_setting_created_at
    from {{ ref('stg_deel_public__organization_settings') }}
    where key = 'mandatory_overdue_fee'
),

ats_enabled_organizations as (
    select
        f.organization_id,
        f.created_at as ats_enabled_at
    from {{ ref('stg_deel_ats__organization_features') }} as f
        inner join {{ ref('stg_deel_ats__features') }} as d
            on f.feature_id = d.features_id
    where
        d.slug = 'ats_base'
    qualify row_number() over (partition by f.organization_id order by f.created_at desc) = 1 and f.deleted_at is null
),

product_admin_tags as (
    select
        organization_id,
        listagg(distinct tag_name, ', ') as tag_name_list,
        boolor_agg(tag_id = 499) as has_reseller_tag,
        boolor_agg(tag_id in ({{ paygroup_tag_ids() }})) as has_paygroup_tag
    from {{ ref('product_admin_tags') }}
    group by all
),

workforce_planning_activations as (
    select
        organization_id,
        is_active as is_workforce_planning_enabled,
        iff(is_active, updated_at, null) as workforce_planning_last_enabled_at
    from {{ ref('stg_deel_public__hris_workforce_planning_activations') }}
),

talent_partner_onbaording as (
    select
        ov.organization_id,
        round(median(timestampdiff('hours', hr.first_job_created_at, ov.created_at)), 0) as median_hours_to_onboard_deel_talent
    from {{ ref('stg_deel_vms__organization_vendors') }} as ov
        left join {{ ref('stg_deel_vms__hirer_settings') }} as hr
            on ov.organization_id = hr.organization_id
    group by all
),

active_deel_talent_orgs as (
    select distinct organization_id
    from {{ ref('stg_deel_vms__vendors') }}
    where vendor_status = 'ACTIVE'
),

orgs_not_paying_engage_plugins as (
    select
        ins.organization_id,
        datediff('day', min(ins.due_date), current_date()) as days_since_earliest_overdue_plugins_invoice_due_date
    from invoice_atts as ins
        inner join {{ ref('int_invoice_line_item') }} as ili
            on
                ili.type in ('ENGAGE_HR_SUITE_SUBSCRIPTION_FEE', 'ENGAGE_PLUGINS_SUBSCRIPTION_FEE')
                and ins.invoice_id = ili.invoice_id
    where
        ins.type = 'ENGAGE_PLUGINS'
        and ins.status = 'pending'
        and ins.paid_at is null

    group by 1
),

final as (
    select
        -- IDs
        org.organization_id,
        org.organization_uuid,
        org.creator_profile_id,
        org.deel_it_agreement_id,
        org.deel_it_activated_by_id,
        aopt.organization_payment_terms_id,
        salesforce_accounts.account_id,
        salesforce_accounts.owner_id,
        salesforce_accounts.csm_id,
        salesforce_accounts.sdr_owner_id,
        salesforce_accounts.sf_onboarding_manager_id, -- OBM field CS
        salesforce_accounts.sf_main_poc_id,
        oss.slack_channel_id,
        hrx.peo_hrx_manager_id,
        salesforce_accounts.deel_it_sdr_account_owner_id,
        salesforce_accounts.deel_it_solutions_consultant_id,
        salesforce_accounts.mobility_sdr_account_owner,
        salesforce_accounts.mobility_sdr_account_owner_email,
        salesforce_accounts.account_access_email_chain,
        salesforce_accounts.account_owner_management_email_chain,
        salesforce_accounts.csm_management_email_chain,
        gs.gs_company_id,
        salesforce_accounts.hris_solutions_consultant_id,

        -- Strings
        org.name,
        org.legal_company_name,
        org.legal_company_name_clean,
        org.domain,
        org.type,
        org.compliance_review,
        org.deel_it_status,
        org.multiple_signatures,
        org.contract_creation_approval_policy_status,
        org.headquarters_country,
        org_admins.organization_admin_emails,
        org_admins.organization_admin_user_ids,
        org_team_managers.team_manager_emails,
        coalesce(ocfle.country_code, 'Unknown') as legal_entity_country_code,
        coalesce(ocfle.province, 'Unknown') as legal_entity_province,
        coalesce(ocfle.city, 'Unknown') as legal_entity_city,
        org.financial_poc_full_name,
        org.financial_poc_email,
        poc.poc_first_name,
        poc.poc_last_name,
        poc.poc_email,
        poc.poc_phone_number,
        poc.poc_profile_id,
        poc.poc_emails_list,
        poc.poc_full_names_list,
        aopt.netx_description,
        aopt.netx_type,
        aopt.netx_status,
        salesforce_accounts.account_name,
        salesforce_accounts.account_type,
        salesforce_accounts.website,
        salesforce_accounts.billing_country_code,
        salesforce_accounts.source,
        salesforce_accounts.company_segment,
        coalesce(salesforce_accounts.company_size_segment, 'No SF Data') as company_size_segment,
        ics.csm_segment as account_csm_segment, -- this is a segmenting specific to cs team
        ics.expected_csm_client_segment,
        salesforce_accounts.industry,
        salesforce_accounts.account_owner,
        salesforce_accounts.account_owner_email,
        salesforce_accounts.account_owner_region,
        salesforce_accounts.account_owner_sub_region,
        salesforce_accounts.account_owner_segment,
        salesforce_accounts.account_owner_manager_name,
        salesforce_accounts.sf_onboarding_manager_name,
        salesforce_accounts.csm,
        salesforce_accounts.csm_email,
        salesforce_accounts.sdr_owner,
        salesforce_accounts.sdr_owner_email,
        salesforce_accounts.alliance_account_name,
        salesforce_accounts.alliance_manager,
        aopt.netx_days_until_payment_due,
        salesforce_accounts.partner_ref_code,
        salesforce_accounts.credit_control_email,
        salesforce_accounts.cs_customer_tier,
        salesforce_accounts.main_poc_territory,
        salesforce_accounts.ae_territory_designation,
        salesforce_accounts.sf_onboarding_status,
        salesforce_accounts.sf_stage,
        gs.csm_journey,
        gs.collections_handover_reason,
        org.eor_early_invoice_currency,
        eaa.engage_apps_active_list,
        org.screening_status,
        oss.slack_channel_name,
        hrx.peo_hrx_manager_full_name,
        hrx.peo_hrx_manager_email,
        lia.line_item_approval_policy_type,
        salesforce_accounts.deel_it_sdr_owner,
        salesforce_accounts.deel_it_sdr_email,
        salesforce_accounts.deel_it_solution_consultant,
        salesforce_accounts.deel_it_solution_consultant_email,
        cct.credit_control_tags_list,
        cct.simplified_credit_control_tag,
        salesforce_accounts.linkedin_url,
        active_integrations.enabled_integrations,
        salesforce_accounts.deel_it_csm_owner,
        salesforce_accounts.deel_it_csm_email,
        salesforce_accounts.account_tags,
        salesforce_accounts.hris_solutions_consultant_name,
        salesforce_accounts.hris_solutions_consultant_email,
        product_admin_tags.tag_name_list,

        -- Numbers
        lepo.count_entities,
        lepo.count_cdd_entities,
        lepo.count_cdd_approved_entities,
        tsi.average_ticket_sentiment,
        ocp.churn_predicted_probability,
        equity.count_equities,
        equity.count_profiles_w_equity,
        salesforce_accounts.account_initial_mrr,
        org_custom_documents.num_custom_documents,
        org.count_eor_overdue_invoices,
        org.total_eor_overdue_invoices_amount,
        cps.late_payment_fee as payment_settings_late_payment_fee,
        salesforce_accounts.total_workforce,
        salesforce_accounts.total_workforce_nam,
        salesforce_accounts.total_workforce_latam,
        salesforce_accounts.total_workforce_emea,
        salesforce_accounts.total_workforce_apac,
        org.credit_score_probability,
        org.credit_score,
        aopt.netx_fee,
        oss.slack_node,
        tpo.median_hours_to_onboard_deel_talent,
        onpep.days_since_earliest_overdue_plugins_invoice_due_date,

        -- Booleans
        org.has_early_invoice_processing,
        org.is_ea_redlining_allowed,
        org.is_ea_review_allowed,
        org.ea_review_default_value,
        org.is_eor_amendments_v2_enabled,
        org.deel_hr_enabled,
        org.has_api_enabled,
        org.engage_billing_status,
        org.deel_hr_access_status_changed_at,
        org.is_offboarding_fee_waived,
        org.has_insights_enabled,
        abe.is_auto_billing_enabled,
        abe.is_autopay_enabled,
        ci.is_churn,
        apiu.organization_id is not null as is_using_api,
        iff(tfrt.organization_id is not null, true, false) as is_tfour_release,
        coalesce(tc.organization_id is not null, false) as is_trading_company,
        dd_settings.is_daily_digest_active,
        verification_letter_settings.enabled as is_verification_letter_settings_enabled,
        oss.is_support_enabled,
        salesforce_accounts.is_opted_out_of_reference_participation,
        bgc_orgs.org_request_bgc as has_org_requested_bgc,
        bgc_orgs.organization_id is not null as org_has_bgc_account,
        apcc.has_contract_creation_approval_policy,
        ofs.organization_id is not null as has_mandatory_overdue_fee,
        iff(aeo.organization_id is not null, true, false) as has_ats_enabled,
        coalesce(product_admin_tags.has_reseller_tag, false) as has_reseller_tag,
        coalesce(product_admin_tags.has_paygroup_tag, false) as has_paygroup_tag,
        gs.key_client_tier_exception,

        -- Booleans - Product Activation Pane on Org
        pa.is_deel_hr_enabled,
        pa.is_global_payroll_enabled,
        -- The old 'is_deel_engage_enabled' field checks if the plugins module is activated for an organization
        -- Note that this does not refer to the full Deel Engage suite but specifically to the plugins module, 
        -- which is now part of Deel HR. The value 'deel_engage' here is set when the Deel Engage Plugins activation 
        -- flow is completed, as referenced in the backend code: 
        -- https://github.com/letsdeel/backend/blob/master/controllers/engage/index.js#L53
        -- This field is being renamed to 'is_deel_plugins_enabled' to better reflect its purpose.
        pa.is_deel_plugins_enabled,
        eaa.platform_plugins_enabled as is_deel_platform_plugins_enabled,
        pa.is_deel_peo_enabled,
        pa.is_deel_shield_enabled,
        pa.is_deel_engage_performance_enabled,
        pa.is_deel_engage_learning_enabled,
        pa.is_deel_engage_career_enabled,
        pa.is_deel_engage_surveys_enabled,
        coalesce(
            pa.is_deel_engage_career_enabled,
            pa.is_deel_engage_learning_enabled,
            pa.is_deel_engage_performance_enabled,
            pa.is_deel_engage_surveys_enabled
        ) as is_deel_engage_enabled,
        usp.usp_enabled_at is not null as is_usp_enabled,
        org.is_deel_it_enabled,
        equity.has_equity,
        org.is_eor_early_invoice_enabled,
        org.is_hris_gender_field_enabled,
        org.is_hris_ethnicity_field_enabled,
        org.is_hris_neurodiversity_field_enabled,
        org.is_hris_pronouns_field_enabled,
        org.is_hris_sexual_orientation_field_enabled,
        org.is_hris_religious_beliefs_field_enabled,
        org.is_hris_veteran_status_field_enabled,
        org.is_hris_disability_status_field_enabled,
        org.is_hris_direct_employee_payroll_data_collection_enabled,
        org.is_whitelabel_enabled,
        org.is_skip_severance_deposit_enabled,
        org.is_skip_sensitive_severance_deposit_enabled,
        iff(ewa.ewa_organizations_id is not null and ewa.status = 'ACTIVE', true, false) as is_earned_wage_access_enabled,
        wfp.is_workforce_planning_enabled,
        ado.organization_id is not null as is_active_deel_talent_partner,

        -- Booleans - Product Interest
        coalesce(point.organization_id is not null, false) as has_product_interest,
        coalesce(point.has_eor_interest, false) as has_eor_interest,
        coalesce(point.has_ic_interest, false) as has_ic_interest,
        coalesce(point.has_deel_hr_interest, false) as has_deel_hr_interest,
        coalesce(point.has_gp_interest, false) as has_gp_interest,
        coalesce(point.has_engage_interest, false) as has_engage_interest,
        coalesce(point.has_peo_interest, false) as has_peo_interest,

        -- Booleans - Credit Control

        org.is_contractor_payout_blocked,
        org.is_deposit_refund_blocked,
        org.is_blocked,
        org.credit_score_prediction,
        ccs.has_entities_w_gp_early_payouts_allowed,
        ccs.has_entities_w_gp_notifications_enabled,
        ccs.has_entities_w_eor_early_payouts_allowed,
        coalesce(ccs.has_entities_w_eor_notifications_enabled, false) as has_entities_w_eor_notifications_enabled,
        coalesce(cca.has_blocked_withdrawals_from_balance, false) as has_blocked_withdrawals_from_balance,
        cca.is_written_off,
        cca.is_eor_contract_onboarding_blocked,
        cca.is_increasing_eor_spending_blocked,
        cca.is_gp_deposit_refunds_blocked,
        iff(fip.organization_id is null, true, false) as has_paid_all_first_invoices_ontime,


        -- Dates
        iff(
            falpipo.first_deposit_date is null
            or falpipo.first_payment_date is null,
            coalesce(falpipo.first_deposit_date, falpipo.first_payment_date),
            least(falpipo.first_deposit_date, falpipo.first_payment_date)
        ) as first_payment_date_including_deposits,
        falpipo.last_payment_date_including_deposits,
        falpipo.first_deposit_date,
        falpipo.first_payment_date,
        falpipo.last_payment_date,
        falpipo.first_prepaid_invoice_payment_date,
        falpipo.last_prepaid_invoice_payment_date,
        rdpo.last_saas_revenue_date,
        lcm.max_churn_month,
        rdpo.min_revenue_date,
        ofs.mandatory_overdue_fee_setting_created_at,

        -- Timestamps
        ocp.predicted_at as churn_predicted_at,
        falpipo.first_due_date,
        falpipo.first_real_invoice_created_at,
        org.max_eor_overdue_invoice_due_at,
        org.min_eor_overdue_invoice_due_at,
        org.insights_enabled_at,
        org.whitelabel_enabled_at,
        ered.ea_redlining_enabled_date,
        mfcsd.msa_client_first_signature_timestamp,
        salesforce_accounts.target_first_payment_date as pts_target_first_payment_date,
        org.eor_early_invoice_enabled_at,
        coalesce(first_date_for_organization.first_org_date, org.created_at) as created_at,
        org.created_at as platform_created_at, -- do not transform this column, needs to be a 1:1 with product
        ow.crediting_window_start,
        ow.crediting_window_end,
        ow.crediting_window_end_original,
        aopt.netx_terms_created_at,
        cs.first_credit_score_created_at,
        aeo.ats_enabled_at,
        fco.first_contract_activated_at,
        fco.first_contract_created_at,

        -- Timestamps - Product Activation
        org.deel_it_activated_at,
        pa.deel_hr_last_enabled_at,
        pa.global_payroll_last_enabled_at,
        pa.deel_plugins_last_enabled_at,
        iff(eaa.platform_plugins_enabled, eaa.platform_billing_status_changed_at, null) as deel_platform_plugins_last_enabled_at,
        pa.deel_peo_last_enabled_at,
        pa.deel_shield_last_enabled_at,
        pa.deel_engage_performance_last_enabled_at,
        pa.deel_engage_career_last_enabled_at,
        pa.deel_engage_learning_last_enabled_at,
        pa.deel_engage_surveys_last_enabled_at,
        greatest_ignore_nulls(
            pa.deel_engage_career_last_enabled_at,
            pa.deel_engage_learning_last_enabled_at,
            pa.deel_engage_performance_last_enabled_at,
            pa.deel_engage_surveys_last_enabled_at
        )
            as deel_engage_last_enabled_at,
        abe.auto_billing_first_enabled_at,
        abe.auto_billing_last_enabled_at,
        abe.autopay_first_enabled_at,
        abe.autopay_last_enabled_at,
        ewa.ewa_activated_at,
        usp.usp_enabled_at,
        equity.first_equity_at,
        case
            when
                org.has_insights_enabled
                and org.insights_enabled_at is null                     --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and iomt.initial_chat_timestamp is not null              --we believe the first deel ai chat date would be a good estimate of the insight enable timestamp
                then iomt.initial_chat_timestamp

            when
                org.has_insights_enabled
                and org.insights_enabled_at is null                     --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and iomt.initial_chat_timestamp is null                  --if no first initial chat
                and created_at >= '2023-02-28'::timestamp     --default to org creation date if its after insights initial timestamp
                then created_at

            when
                org.has_insights_enabled
                and org.insights_enabled_at is null                     --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and iomt.initial_chat_timestamp is null                  --if no first initial chat
                and created_at < '2023-02-28'::timestamp      --default to insights initial timestamp if its before insights initial timestamp
                then '2023-02-28'::timestamp

            else
                org.insights_enabled_at

        end as default_insights_enabled_at,
        first_date_for_organization.first_eor_invoice_due_date,
        wfp.workforce_planning_last_enabled_at

    from
        {{ ref('int_acquired_organizations_union') }} as org
        left join {{ ref('int_organization_salesforce') }} as salesforce_accounts
            on org.organization_id = salesforce_accounts.organization_id
        left join first_date_for_organization
            on org.organization_id = first_date_for_organization.organization_id
        left join first_and_last_paid_invoice_per_org as falpipo
            on org.organization_id = falpipo.organization_id
        left join ea_redlining_enabled_date as ered
            on org.organization_id = ered.organization_id
        left join org_admins
            on org.organization_id = org_admins.organization_id
        left join org_team_managers
            on org.organization_id = org_team_managers.organization_id
        left join active_organization_payment_terms as aopt
            on org.organization_id = aopt.organization_id
        left join legal_entities_per_org as lepo
            on org.organization_id = lepo.organization_id
        left join msa_first_client_signature_date as mfcsd
            on org.organization_id = mfcsd.organization_id
        left join auto_billing_enabled as abe
            on org.organization_id = abe.organization_id
        left join organization_country_from_legal_entity as ocfle
            on org.organization_id = ocfle.organization_id
        left join poc_aggregated as poc
            on org.organization_id = poc.organization_id
        left join org_churn_prediction as ocp
            on org.organization_id = ocp.organization_id
        left join ticket_sentiment_indicator as tsi
            on org.organization_id = tsi.organization_id
        left join churn_input as ci
            on org.organization_id = ci.organization_id
        left join api_usage as apiu
            on org.organization_id = apiu.organization_id
        left join tier_four_release_tag as tfrt
            on org.organization_id = tfrt.organization_id
        left join last_churn_month as lcm
            on org.organization_id = lcm.organization_id
        left join {{ ref('int_product_activations') }} as pa
            on org.organization_id = pa.organization_id
        left join equity_by_org as equity
            on org.organization_id = equity.organization_id
        left join trading_companies as tc
            on org.organization_id = tc.organization_id
        left join org_custom_documents
            on org.organization_id = org_custom_documents.organization_id
        left join client_payment_settings as cps
            on org.organization_uuid = cps.organization_uuid
        left join products_of_interest as point
            on org.organization_id = point.organization_id
        left join insights_org_min_timestamp as iomt
            on org.organization_id = iomt.organization_id
        left join daily_digest_active as dd_settings
            on org.organization_id = dd_settings.organization_id
        left join engage_active_apps as eaa
            on org.organization_id = eaa.organization_id
        left join revenue_dates_per_org as rdpo
            on org.organization_id = rdpo.organization_id
        left join org_credit_window as ow
            on org.organization_id = ow.organization_id
        left join credit_control_actions as cca
            on org.organization_id = cca.organization_id
        left join credit_control_settings as ccs
            on org.organization_id = ccs.organization_id
        left join credit_contol_tags as cct
            on org.organization_id = cct.organization_id
        left join credit_scores as cs
            on org.organization_id = cs.organization_id
        left join usp_enablement as usp
            on org.organization_id = usp.organization_id
        left join csm_journey_gainsight as gs
            on org.organization_id = gs.organization_id
        left join organization_slack_settings as oss
            on org.organization_id = oss.organization_id
        left join org_hrx_assignments as hrx
            on org.organization_id = hrx.organization_id
        left join bgc_orgs
            on org.organization_id = bgc_orgs.organization_id
        left join line_item_approval as lia
            on org.organization_id = lia.organization_id
        left join earned_wage_access_orgs as ewa
            on org.organization_id = ewa.ewa_organizations_id
        left join approval_policies_contract_creation as apcc
            on org.organization_id = apcc.organization_id
        left join mandatory_overdue_fees_setting as ofs
            on org.organization_id = ofs.organization_id
        left join ats_enabled_organizations as aeo
            on org.organization_uuid = aeo.organization_id
        left join product_admin_tags
            on org.organization_id = product_admin_tags.organization_id
        left join active_integrations
            on org.organization_id = active_integrations.organization_id
        left join verification_letter_settings
            on org.organization_id = verification_letter_settings.organization_id
        left join first_date_for_organization_contracts_input as fco
            on org.organization_id = fco.organization_id
        left join workforce_planning_activations as wfp
            on org.organization_id = wfp.organization_id
        left join talent_partner_onbaording as tpo
            on org.organization_id = tpo.organization_id
        left join active_deel_talent_orgs as ado
            on org.organization_id = ado.organization_id
        left join org_has_first_invoices_not_paid_on_time as fip
            on org.organization_id = fip.organization_id
        left join orgs_not_paying_engage_plugins as onpep
            on org.organization_id = onpep.organization_id
        left join int_csm_segment as ics
            on org.organization_id = ics.organization_id
)

select *
from final
