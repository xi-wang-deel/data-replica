-- dim_organization.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with first_date_for_organization_profiles_input as ( -- noqa: PRS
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
        organization_id,
        min(created_at) as first_contract_date
    from
        {{ ref('fact_contracts') }}
    where
        created_at is not null
    group by 1
),

first_date_for_organization_invoices_input as (
    select
        base_team.organization_id,
        min(base_invoices.created_at) as first_invoice_date
    from
        {{ ref('base_team') }} as base_team
        inner join {{ ref('base_invoices') }} as base_invoices
            on base_team.team_id = base_invoices.team_id
    where
        base_invoices.created_at is not null
    group by 1
),

first_date_for_organization as (
    select
        base_team.organization_id,
        min(
            least(
                coalesce(base_team.created_at, '2999-12-31'),
                coalesce(first_date_for_organization_profiles_input.first_profile_date, '2999-12-31'),
                coalesce(first_date_for_organization_contracts_input.first_contract_date, '2999-12-31'),
                coalesce(first_date_for_organization_invoices_input.first_invoice_date, '2999-12-31')
            )
        ) as first_org_date
    from
        {{ ref('base_team') }} as base_team
        left join first_date_for_organization_profiles_input as first_date_for_organization_profiles_input
            on base_team.organization_id = first_date_for_organization_profiles_input.organization_id
        left join first_date_for_organization_contracts_input as first_date_for_organization_contracts_input
            on base_team.organization_id = first_date_for_organization_contracts_input.organization_id
        left join first_date_for_organization_invoices_input as first_date_for_organization_invoices_input
            on base_team.organization_id = first_date_for_organization_invoices_input.organization_id
    group by 1
    order by 1 desc
),

legal_entities_active_contracts as (
    select
        -- revisit: this is pointing directly at source rather than adding this to base_team
        public_teams.legal_entity_id,
        count(distinct public_contract.contract_id) as active_contracts
    from {{ ref('stg_deel_public__contract') }} as public_contract
        inner join {{ ref('stg_deel_public__teams') }} as public_teams
            on public_contract.team_id = public_teams.team_id
    where
        public_contract.team_id is not null
        and greatest(public_contract.client_signed_at, public_contract.contractor_signed_at) <= current_date
        and public_teams.legal_entity_id is not null
        -- contract started
        and (public_contract.client_signed_at is not null and public_contract.contractor_signed_at is not null)
        and public_contract.contract_id > 0
        and (
            (
                public_contract.status in
                -- finished or still 'in_progress'
                ('in_progress', 'processing_payment', 'waiting_for_client_payment')
                and public_contract.completed_at is null
            )
            or (
                public_contract.status in ('completed', 'cancelled', 'user_cancelled')
                and public_contract.completed_at >= current_date
            )
        )
    group by 1
    order by 2 desc
),

organization_country_from_legal_entity_temp1 as (
    select
        dim_legal_entity.organization_id,
        dim_legal_entity.country_code,
        dim_legal_entity.province,
        dim_legal_entity.city,
        count(*) as cnt,
        coalesce(sum(legal_entities_active_contracts.active_contracts), 0) as active_contracts
    from {{ ref('dim_legal_entity') }} as dim_legal_entity
        left join legal_entities_active_contracts as legal_entities_active_contracts
            on dim_legal_entity.legal_entity_id = legal_entities_active_contracts.legal_entity_id
    where dim_legal_entity.country_code is not null
    group by 1, 2, 3, 4
),

organization_country_from_legal_entity_temp2 as (
    select *
    from
        organization_country_from_legal_entity_temp1
    qualify
        rank() over (partition by organization_id order by active_contracts desc, country_code asc)
        = 1
),

organization_country_from_legal_entity as (
    select
        organization_id,
        country_code,
        province,
        city
    from
        organization_country_from_legal_entity_temp2
    qualify row_number() over (partition by organization_id order by cnt desc, country_code asc) = 1
),

--fake: revenue generated only in one month, lower than $10, from domains listed by Shuo
fake_org_definition as (
    select
        fact_revenues_base.organization_id,
        count(distinct to_char(fact_revenues_base.revenue_date, 'YYYY-MM')) as unique_revenue_months,
        sum(fact_revenues_base.revenue_in_usd) as revenue_in_usd
    from {{ ref('fact_revenues_base') }} as fact_revenues_base
        left join {{ ref('dim_profile') }} as dim_profile
            on
                fact_revenues_base.profile_id = dim_profile.profile_id
                and dim_profile.domain in ('gmail', 'hotmail', 'me', 'yahoo', 'qq', 'outlook', 'live')
    where
        dim_profile.profile_id is not null
    group by 1
    having
        sum(fact_revenues_base.revenue_in_usd) < 10
        and count(distinct to_char(fact_revenues_base.revenue_date, 'YYYY-MM')) = 1
),

churn_input as (
    select
        fact_revenues_base.organization_id,
        max(fact_revenues_base.revenue_date) as last_saas_revenue_date
    from
        {{ ref('fact_revenues_base') }} as fact_revenues_base
        inner join {{ ref('dim_revenue_stream') }} as dim_revenue_stream
            on fact_revenues_base.revenue_stream_id = dim_revenue_stream.revenue_stream_id
    where
        dim_revenue_stream.is_saas = true
        and fact_revenues_base.contract_id is not null
    group by 1
),

contracts_input as (
    select
        fact_contracts.organization_id,
        count_if(fact_contracts.contract_type = 'eor' and fact_contracts.status in ('in_progress', 'processing_payment'))
            as eor_contracts_count,
        count_if(fact_contracts.contract_type = 'eor' and fact_eor_contracts.was_healthcare_ever_offered = true)
            as eor_contracts_healthcare_offered_count,
        count_if(
            fact_contracts.contract_type not in ('eor', 'employee')
            and fact_contracts.status in ('in_progress', 'processing_payment')
        ) as noneor_contracts_count,
        count_if(fact_contracts.contract_type = 'eor') as total_eor_contracts_ever,
        count_if(fact_contracts.has_work_visa = true) as total_contracts_ever_w_work_visa,
        count(*) as total_contracts_ever
    from
        {{ ref('fact_contracts') }} as fact_contracts
        left join {{ ref('fact_eor_contracts') }} as fact_eor_contracts
            on fact_contracts.contract_id = fact_eor_contracts.contract_id
    group by 1
),

expected_contracts_from_opptys as (
    select
        account_id,
        sum(expected_contractors) as sum_expected_contractors,
        sum(expected_shield) as sum_expected_shield,
        sum(expected_ftes) as sum_expected_ftes
    from {{ ref('active_salesforce_opportunities') }}
    where
        expected_contractors > 0
        or expected_shield > 0
        or expected_ftes > 0
    group by 1
    order by 1
),

sales_crediting_window_input as ( -- DTSD-282
    select
        fact_contracts.organization_id,
        to_date(min(
            case
                when
                    fact_contracts.contract_type = 'eor'
                    and fact_eor_contracts.first_deposit_paid_at is not null
                    and fact_contracts.first_payment_at is not null
                    then
                        least(fact_eor_contracts.first_deposit_paid_at, fact_contracts.first_payment_at)
                when
                    fact_contracts.contract_type = 'eor'
                    and (fact_eor_contracts.first_deposit_paid_at is not null or fact_contracts.first_payment_at is not null)
                    then coalesce(fact_eor_contracts.first_deposit_paid_at, fact_eor_contracts.sow_effective_date)
                when
                    fact_contracts.contract_type = 'eor'
                    and fact_eor_contracts.first_deposit_paid_at is null
                    and fact_contracts.first_payment_at is null
                    and fact_contracts.contractor_signed_at is not null
                    and fact_contracts.client_signed_at is not null
                    then fact_eor_contracts.sow_effective_date
                when fact_contracts.contract_type != 'eor' then fact_contracts.first_payment_at
            end
        )) as crediting_window_start_dt
    from
        {{ ref('fact_contracts') }} as fact_contracts
        left outer join {{ ref('fact_eor_contracts') }} as fact_eor_contracts
            on fact_contracts.contract_id = fact_eor_contracts.contract_id
    where
        fact_contracts.organization_id is not null
        and fact_contracts.contract_type not in ('commission', 'employee', 'unknown', 'global_payroll')
    group by 1
),

active_contract_stats as (
    select
        all_contracts_activity.organization_id,
        count(distinct all_contracts_activity.contract_id) as count_total_contracts_active,
        count(distinct case when all_contracts_activity.contract_type_main = 'eor' then all_contracts_activity.contract_oid end)
            as count_eor_contracts_active,
        count(distinct case when all_contracts_activity.contract_type_group = 'milestone' then all_contracts_activity.contract_oid end)
            as count_milestone_contracts_active,
        count(distinct case when all_contracts_activity.contract_type_group = 'fixed' then all_contracts_activity.contract_oid end)
            as count_fixed_contracts_active,
        count(distinct case when all_contracts_activity.contract_type_group = 'payg' then all_contracts_activity.contract_oid end)
            as count_payg_contracts_active,
        count(
            distinct case
                when all_contracts_activity.contract_type_main = 'ic' and all_contracts_activity.is_shielded then all_contracts_activity.contract_oid
            end
        ) as count_shielded_contracts_active,
        count(distinct case when all_contracts_activity.contract_type_group = 'hris' then all_contracts_activity.contract_oid end)
            as count_hris_contracts_active,
        count(distinct case when all_contracts_activity.contract_type_group = 'gp' then all_contracts_activity.contract_oid end)
            as count_gp_contracts_active,
        count(distinct case when fact_contracts.has_work_visa = true then all_contracts_activity.contract_oid end)
            as count_total_contracts_active_w_work_visa
    from {{ ref('all_contracts_activity') }} as all_contracts_activity
        inner join {{ ref('fact_contracts') }} as fact_contracts
            on all_contracts_activity.contract_oid = fact_contracts.contract_oid
    where
        to_char(all_contracts_activity.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and all_contracts_activity.is_month_last_day_or_now = 1
    group by 1
),

vitally_accounts as (
    select
        vitally_deel_accounts.organization_id,
        vitally_deel_accounts.is_organization_churned_vitally,
        vitally_deel_accounts.poc_profile_id,
        deel_public_profile.first_name as poc_first_name,
        deel_public_profile.last_name as poc_last_name,
        deel_public_profile.email as poc_email,
        deel_public_profile.phone_number as poc_phone_number
    from
        {{ ref('stg_vitally_deel__accounts') }} as vitally_deel_accounts
        left join {{ ref('stg_deel_public__profile') }} as deel_public_profile
            on vitally_deel_accounts.poc_profile_id = deel_public_profile.profile_id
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

connected_integrations as (
    select
        organization_id,
        min(activated_at)::date as min_integration_date,
        count(distinct integration_id) as ever_integrations_count,
        count(distinct iff(deleted_at is null, integration_id, null)) as integrations_count,
        count(distinct iff(activated_at is not null, integration_id, null)) as ever_integrations_activated_count,
        count(distinct iff(activated_at is not null and deleted_at is null, integration_id, null)) as integrations_activated_count,
        ever_integrations_count > 0 as ever_had_integration,
        integrations_count > 0 as has_integration,
        ever_integrations_activated_count > 0 as ever_had_active_integration,
        integrations_activated_count > 0 as has_active_integration
    from {{ ref('fact_integrations') }}
    group by 1
),

org_ic_discount_end_dates as ( -- latest IC discount end date per org
    select
        organization_id,
        max(trial_end_at)::date as max_discount_ic_end_at
    from {{ ref('fact_saas_fees') }}
    where type = 'per_contract'
    group by 1
),

api_usage as (
    select distinct organization_id
    from {{ ref('int_datadog_external_api_logs') }}
),

roots_engage_status as (
    select
        engage_company.deel_organization_id as organization_id,
        engage_company_billing.status as engage_billing_status
    from
        {{ ref('stg_roots_engage__company') }} as engage_company
        left join {{ ref('stg_roots_engage__company_billing_info') }} as engage_company_billing
            on engage_company.company_id = engage_company_billing.company_id
    -- the qualify clause with the row_number() window function ensures that for each `deel_organization_id`, 
    -- only the most recent record (based on the `users_last_updated_at` column) is included in the result set
    -- this helps in filtering out any duplicate entries for the same organization (currently for 8326, 30918)
    qualify
        row_number()
            over (
                partition by engage_company.deel_organization_id
                order by engage_company.users_last_updated_at desc
            )
        = 1
),

last_churn_month as (
    select
        organization_id,
        max(analysed_month) as max_churn_month
    from {{ ref('int_churn_and_retention') }}
    where
        analysed_month < date_trunc(month, current_date())
        and organization_activity_type = 'churn'
    group by 1
),

org_churn_prediction as (
    select
        organization_id,
        churn_predicted_probability,
        churn_predicted_at
    from {{ ref('stg_machine_learning_deel__org_churn_prediction') }}
    where analysed_month = date_trunc(month, current_date()) - interval '1 month'
),

ticket_sentiment_indicator as (
    select
        organization_id,
        avg(ticket_sentiment) as average_ticket_sentiment
    from {{ ref('int_zd_sentiment') }}
    where created_at >= current_date() - interval '3 months'
    group by 1
),

-- saas revenue in usd generated in past 6 months requested by Shuo
organization_saas_revenue_latest_6months as (
    select
        fact_revenues_base.organization_id,
        sum(fact_revenues_base.revenue_in_usd) as saas_revenue_latest_6months
    from
        {{ ref('fact_revenues_base') }} as fact_revenues_base
        left join {{ ref('dim_revenue_stream') }} as dim_revenue_stream
            on fact_revenues_base.revenue_stream_id = dim_revenue_stream.revenue_stream_id
    where
        dim_revenue_stream.is_saas = true
        and fact_revenues_base.revenue_date >= date_trunc(month, current_date) - interval '6 Month'
        and fact_revenues_base.revenue_date < date_trunc(month, current_date)
    group by 1
),

organization_revenues_monthly_previous as ( -- pull in previous month for comparison revenue values
    select *
    from {{ ref('organization_revenues_monthly') }}
    where month_date = date_trunc(month, current_date) - interval '1 Month'
),

organization_revenues_monthly_current as ( -- pull in latest month for running total revenues
    select *
    from {{ ref('organization_revenues_monthly') }}
    where is_latest_month = true
),

final as (
    select distinct

        -- IDs
        base_organization.organization_id,
        sf_account_active_accounts.account_id,
        sf_account_active_accounts.owner_id,
        sf_account_active_accounts.csm_id,
        sf_account_active_accounts.sf_onboarding_manager_id, -- OBM field CS
        sf_account_active_accounts.main_poc_id as sf_main_poc_id,
        vitally_accounts.poc_profile_id,
        base_organization.organization_payment_terms_id,

        -- Strings
        base_organization.name,
        base_organization.legal_company_name,
        base_organization.legal_company_name_clean,
        base_organization.domain,
        base_organization.type,
        base_organization.organization_admin_emails,
        base_organization.team_manager_emails,
        sf_account_active_accounts.account_name,
        sf_account_active_accounts.account_type,
        sf_account_active_accounts.website,
        sf_account_active_accounts.billing_country_code,
        coalesce(organization_country_from_legal_entity.country_code, 'Unknown') as legal_entity_country_code,
        coalesce(organization_country_from_legal_entity.province, 'Unknown') as legal_entity_province,
        coalesce(organization_country_from_legal_entity.city, 'Unknown') as legal_entity_city,
        sf_account_active_accounts.source,
        sf_account_active_accounts.company_segment,
        coalesce(sf_account_active_accounts.company_size_segment, 'No SF Data') as company_size_segment,
        sf_account_active_accounts.account_csm_segment, -- this is a segmenting specific to cs team
        sf_account_active_accounts.industry as industry,
        sf_owner_users.user_name as account_owner,
        sf_owner_users.user_email as account_owner_email,
        sf_onboarding_manager_users.user_name as sf_onboarding_manager_name,
        sf_salesforce_csm_users.user_name as csm,
        sf_salesforce_csm_users.user_email as csm_email,
        alliance_source_active_accounts.account_name as alliance_account_name,
        sf_alliance_manager_users.user_name as alliance_manager,
        base_organization.financial_poc_full_name,
        base_organization.financial_poc_email,
        vitally_accounts.poc_first_name,
        vitally_accounts.poc_last_name,
        vitally_accounts.poc_email,
        vitally_accounts.poc_phone_number,
        salesforce_accounts.credit_control_email,
        sf_account_active_accounts.cs_customer_tier,
        sf_account_active_accounts.main_poc_territory,
        sf_account_active_accounts.sf_onboarding_status,
        roots_engage_status.engage_billing_status,
        sf_account_active_accounts.sf_stage,
        base_organization.netx_description,
        base_organization.netx_type,
        base_organization.netx_status,

        -- TODO: Remove window functions
        coalesce(
            first_value(fact_inbound_leads.channel_first_touch)
                over (partition by base_organization.organization_id order by fact_inbound_leads.created_date desc),
            first_value(fact_outbound_leads.channel_first_touch)
                over (partition by base_organization.organization_id order by fact_outbound_leads.created_date desc)
        ) as marketing_channel_first,
        coalesce(
            first_value(fact_inbound_leads.channel_last_touch)
                over (partition by base_organization.organization_id order by fact_inbound_leads.created_date desc),
            first_value(fact_outbound_leads.channel_last_touch)
                over (partition by base_organization.organization_id order by fact_outbound_leads.created_date desc)
        ) as marketing_channel_last,
        coalesce(
            first_value(fact_inbound_leads.campaign_first_touch)
                over (partition by base_organization.organization_id order by fact_inbound_leads.created_date desc),
            first_value(fact_outbound_leads.campaign_first_touch)
                over (partition by base_organization.organization_id order by fact_outbound_leads.created_date desc)
        ) as marketing_campaign_first,
        coalesce(
            first_value(fact_inbound_leads.campaign_last_touch)
                over (partition by base_organization.organization_id order by fact_inbound_leads.created_date desc),
            first_value(fact_outbound_leads.campaign_last_touch)
                over (partition by base_organization.organization_id order by fact_outbound_leads.created_date desc)
        ) as marketing_campaign_last,
        coalesce(
            first_value(fact_inbound_leads.ad_first_touch)
                over (partition by base_organization.organization_id order by fact_inbound_leads.created_date desc),
            first_value(fact_outbound_leads.ad_first_touch)
                over (partition by base_organization.organization_id order by fact_outbound_leads.created_date desc)
        ) as marketing_ad_first,
        coalesce(
            first_value(fact_inbound_leads.ad_last_touch)
                over (partition by base_organization.organization_id order by fact_inbound_leads.created_date desc),
            first_value(fact_outbound_leads.ad_last_touch)
                over (partition by base_organization.organization_id order by fact_outbound_leads.created_date desc)
        ) as marketing_ad_last,
        first_value(salesforce_model.shared_partner_ref_code) ignore nulls
            over (partition by base_organization.organization_id order by salesforce_model.opportunity_created_date asc)
            as partner_ref_code,

        -- Numbers
        datediff('months', base_organization.first_payment_date_including_deposits, current_date()) as org_age_in_months,
        ticket_sentiment_indicator.average_ticket_sentiment,
        org_churn_prediction.churn_predicted_probability,
        -- Active Contracts Stats
        active_contract_stats.count_total_contracts_active,
        active_contract_stats.count_eor_contracts_active,
        active_contract_stats.count_milestone_contracts_active,
        active_contract_stats.count_fixed_contracts_active,
        active_contract_stats.count_payg_contracts_active,
        active_contract_stats.count_shielded_contracts_active,
        active_contract_stats.count_gp_contracts_active,
        active_contract_stats.count_hris_contracts_active,
        active_contract_stats.count_total_contracts_active_w_work_visa,
        -- Contract Stats
        contracts_input.eor_contracts_count,
        contracts_input.noneor_contracts_count,
        contracts_input.total_contracts_ever,
        contracts_input.total_eor_contracts_ever,
        contracts_input.total_contracts_ever_w_work_visa,
        expected_contracts_from_opptys.sum_expected_contractors,
        expected_contracts_from_opptys.sum_expected_shield,
        expected_contracts_from_opptys.sum_expected_ftes,
        base_organization.netx_days_until_payment_due,
        -- MRR
        organization_revenues_monthly_previous.mrr_in_usd as sum_mrr,
        organization_revenues_monthly_previous.eor_mrr_in_usd as sum_eor_mrr,
        organization_revenues_monthly_previous.milestone_mrr_in_usd as sum_milestone_mrr,
        organization_revenues_monthly_previous.fixed_mrr_in_usd as sum_fixed_mrr,
        organization_revenues_monthly_previous.payg_mrr_in_usd as sum_payg_mrr,
        organization_revenues_monthly_previous.shield_mrr_in_usd as sum_shield_mrr,
        organization_revenues_monthly_previous.other_mrr_in_usd as sum_other_mrr,
        -- Revenue
        organization_revenues_monthly_previous.latest_saas_revenue_change as latest_revenue_saas_change,
        organization_revenues_monthly_previous.saas_revenue_in_usd
        - organization_revenues_monthly_previous.previous_saas_revenue_in_usd as latest_revenue_saas_diff,
        organization_revenues_monthly_previous.latest_revenue_change as latest_revenue_change,
        organization_revenues_monthly_previous.revenue_in_usd as last_month_revenue,
        organization_revenues_monthly_previous.saas_revenue_in_usd as last_month_revenue_saas,
        organization_revenues_monthly_previous.non_saas_revenue_in_usd as last_month_revenue_non_saas,
        organization_saas_revenue_latest_6months.saas_revenue_latest_6months as saas_revenue_latest_6months,
        organization_revenues_monthly_current.total_revenue_in_usd as total_revenue,
        organization_revenues_monthly_current.total_saas_revenue_in_usd as total_revenue_saas,
        organization_revenues_monthly_current.total_eor_revenue_in_usd as total_revenue_eor,
        organization_revenues_monthly_current.total_contractor_revenue_in_usd as total_revenue_contractor,
        organization_revenues_monthly_current.total_shield_revenue_in_usd as total_revenue_shield,
        organization_revenues_monthly_current.total_other_revenue_in_usd as total_revenue_other,
        -- ARR
        organization_revenues_monthly_previous.arr_in_usd as total_arr,
        organization_revenues_monthly_previous.saas_arr_in_usd as total_arr_saas,
        organization_revenues_monthly_previous.non_saas_arr_in_usd as total_arr_non_saas,

        -- Boolean
        base_organization.deel_hr_enabled,
        base_organization.has_early_invoice_processing,
        base_organization.is_ea_redlining_allowed,
        base_organization.is_ea_review_allowed,
        base_organization.ea_review_default_value,
        base_organization.is_offboarding_fee_waived,
        base_organization.is_auto_billing_enabled,
        base_organization.has_insights_enabled,
        vitally_accounts.is_organization_churned_vitally,
        connected_integrations.has_integration,
        connected_integrations.has_active_integration,
        iff(fake_org_definition.organization_id is not null, true, false) as is_fake_org,
        case
            when churn_input.last_saas_revenue_date is null then null
            when date_trunc('month', churn_input.last_saas_revenue_date) < date_trunc('month', current_timestamp() - interval '2 months') then true
            else false
        end as is_churn,
        iff(contracts_input.eor_contracts_healthcare_offered_count > 0, true, false) as was_eor_healthcare_ever_offered,
        iff(tier_four_release_tag.organization_id is not null, true, false) as is_tfour_release,
        api_usage.organization_id is not null as is_using_api,

        -- Dates
        base_organization.first_payment_date_including_deposits,
        base_organization.first_deposit_date,
        base_organization.first_payment_date,
        base_organization.last_payment_date,
        org_ic_discount_end_dates.max_discount_ic_end_at,
        sales_crediting_window_input.crediting_window_start_dt,
        connected_integrations.min_integration_date,
        churn_input.last_saas_revenue_date,
        last_churn_month.max_churn_month,

        -- Timestamps
        base_organization.deel_hr_access_status_changed_at,
        base_organization.first_due_date,
        base_organization.ea_redlining_enabled_date,
        base_organization.msa_client_first_signature_timestamp,
        sf_account_active_accounts.target_first_payment_date as pts_target_first_payment_date,
        org_churn_prediction.churn_predicted_at,
        coalesce(first_date_for_organization.first_org_date, base_organization.created_at) as created_date

        -- Semi Structured Data

    from {{ ref('base_organization') }} as base_organization
        left join {{ ref('stg_deel_public__salesforce_accounts') }} as salesforce_accounts
            on base_organization.organization_id = salesforce_accounts.organization_id
        left join {{ ref('active_salesforce_accounts') }} as sf_account_active_accounts
            on salesforce_accounts.sf_account_id = sf_account_active_accounts.account_id
        left join {{ ref('active_salesforce_accounts') }} as alliance_source_active_accounts
            on sf_account_active_accounts.alliance_source_account_id = alliance_source_active_accounts.account_id
        left join {{ ref('active_salesforce_users') }} as sf_alliance_manager_users
            on sf_account_active_accounts.alliance_manager_id = sf_alliance_manager_users.user_id
        left join {{ ref('active_salesforce_users') }} as sf_owner_users
            on sf_account_active_accounts.owner_id = sf_owner_users.user_id
        left join {{ ref('active_salesforce_users') }} as sf_salesforce_csm_users
            on sf_account_active_accounts.csm_id = sf_salesforce_csm_users.user_id
        left join {{ ref('active_salesforce_users') }} as sf_onboarding_manager_users
            on sf_account_active_accounts.sf_onboarding_manager_id = sf_onboarding_manager_users.user_id
        left join {{ ref('salesforce_model') }} as salesforce_model
            on sf_account_active_accounts.account_id = salesforce_model.account_id
        left join {{ ref('fact_inbound_leads') }} as fact_inbound_leads
            on salesforce_model.opportunity_id = fact_inbound_leads.opportunity_id
        left join {{ ref('fact_outbound_leads') }} as fact_outbound_leads
            on salesforce_model.opportunity_id = fact_outbound_leads.opportunity_id
        left join first_date_for_organization
            on
                base_organization.organization_id = first_date_for_organization.organization_id
                and first_date_for_organization.first_org_date is not null
        left join organization_country_from_legal_entity
            on base_organization.organization_id = organization_country_from_legal_entity.organization_id
        left join fake_org_definition
            on base_organization.organization_id = fake_org_definition.organization_id
        left join organization_saas_revenue_latest_6months
            on base_organization.organization_id = organization_saas_revenue_latest_6months.organization_id
        left join churn_input
            on base_organization.organization_id = churn_input.organization_id
        left join contracts_input
            on base_organization.organization_id = contracts_input.organization_id
        left join expected_contracts_from_opptys
            on sf_account_active_accounts.account_id = expected_contracts_from_opptys.account_id
        left join sales_crediting_window_input
            on base_organization.organization_id = sales_crediting_window_input.organization_id
        left join active_contract_stats
            on base_organization.organization_id = active_contract_stats.organization_id
        left join organization_revenues_monthly_previous
            on base_organization.organization_id = organization_revenues_monthly_previous.organization_id
        left join organization_revenues_monthly_current
            on base_organization.organization_id = organization_revenues_monthly_current.organization_id
        left join vitally_accounts
            on base_organization.organization_id = vitally_accounts.organization_id
        left join tier_four_release_tag
            on base_organization.organization_id = tier_four_release_tag.organization_id
        left join connected_integrations
            on base_organization.organization_id = connected_integrations.organization_id
        left join api_usage
            on base_organization.organization_id = api_usage.organization_id
        left join roots_engage_status
            on base_organization.organization_id = roots_engage_status.organization_id
        left join org_ic_discount_end_dates
            on base_organization.organization_id = org_ic_discount_end_dates.organization_id
        left join last_churn_month
            on base_organization.organization_id = last_churn_month.organization_id
        left join org_churn_prediction
            on base_organization.organization_id = org_churn_prediction.organization_id
        left join ticket_sentiment_indicator
            on base_organization.organization_id = ticket_sentiment_indicator.organization_id
)

select *
from final
