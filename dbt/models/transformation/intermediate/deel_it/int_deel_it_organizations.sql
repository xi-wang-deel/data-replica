-- int_deel_it_organizations

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_organizations as (

    select
        id,
        deel_uuid,
        deel_it_ready,
        deel_last_updated_at,
        id_deprecated,
        partner_organization_id,
        name as organization_name,
        organization_type,
        status,
        created_at,
        customer_since,
        currency,
        device_config_required,
        laptop_config_fee_amount,
        laptop_config_fee_currency,
        credit_limit_amount,
        credit_limit_currency,
        welcome_packs_enabled,
        service_desk_enabled,
        default_payment_type,
        is_self_sign_up,
        size,
        host_agent_enabled,
        rental_cancellation_discount,
        byod_activation_fee_amount,
        byod_activation_fee_currency,
        byod_storage_fee_amount,
        byod_storage_fee_currency
    from {{ ref('stg_deel_it_public__organizations') }}

),

raw_subscriptions as (
    -- Extract MDM subscription details for active organizations
    -- Filters for current MDM subscriptions that are active today and not deleted
    select
        organization_id,
        true as mdm_enabled,
        quantity as mdm_count,
        unit_price_amount as mdm_fee_amount,
        unit_price_currency as mdm_fee_currency
    from {{ ref('stg_deel_it_public__subscriptions') }}
    where
        billing_type = 'mdm' 
        --coalesce is used to handle the case where the end_on is null, which means the subscription is active indefinitely
        and current_date between start_date and coalesce(end_date, current_date())
        and deleted_at is null

),

raw_tcv as (

    select
        reporting_date,
        organization_id,
        reporting_type,
        tcv_usd,
        tcv_gbp
    from {{ ref('int_deel_it_bookings') }}

),

org_tcv_daily as (

    select
        reporting_date,
        organization_id,
        sum(tcv_usd) as tcv_usd,
        sum(tcv_gbp) as tcv_gbp
    from raw_tcv
    group by reporting_date, organization_id

),

org_tcv as (

    select
        organization_id,
        sum(tcv_usd) as org_tcv_all_time_usd,
        sum(tcv_gbp) as org_tcv_all_time_gbp
    from org_tcv_daily
    group by organization_id

),

org_first_order_dates as (

    select
        organization_id,
        first_order_date,
        first_order_plus_3_months
    from {{ ref('int_deel_it_org_first_order_date') }}

),

user_count as (

    select
        users.organization_id,
        count(distinct users.user_id) as count_all_users,
        count(
            distinct
            case
                when users.is_manager
                    then users.user_id
            end
        ) as count_managers,
        count(
            distinct
            case
                when users.is_manager and users.has_logged_on
                    then users.user_id
            end
        ) as count_managers_logged_in,
        count(
            distinct
            case
                when users.is_manager and users.has_logged_on_more_then_once
                    then users.user_id
            end
        ) as count_managers_logged_in_more_then_once,
        count(
            distinct
            case
                when users.created_date < org_first_order_dates.first_order_plus_3_months
                    then users.user_id
            end
        ) as count_users_first_three_months,
        count(
            distinct
            case
                when users.has_been_equipped
                    then users.user_id
            end
        ) as count_equipped_users,
        count(
            distinct
            case
                when users.has_been_equipped_with_laptop
                    then users.user_id
            end
        ) as count_laptop_equipped_users,
        count(
            distinct
            case
                when users.dse_completed
                    then users.user_id
            end
        ) as count_dse_completed_users
    from {{ ref('int_deel_it_users') }} as users
        left join org_first_order_dates
            on users.organization_id = org_first_order_dates.organization_id
    group by users.organization_id

),

org_account_map as (

    select
        organization_id,
        account_id
    from {{ ref('int_deel_it_organization_account_map') }}

),

accounts as (

    select
        id,
        handover_date,
        domain
    from {{ ref('stg_hofy_s3__salesforce_accounts') }}
    where
        coalesce(
            organization_id_uuid,
            cast(organization_id_deprecated as string)
        ) is not null
        and handover_date is not null

),

org_tcv_first_7d as (

    select
        org_tcv_daily.organization_id,
        sum(org_tcv_daily.tcv_usd) as org_tcv_first_7days_usd,
        sum(org_tcv_daily.tcv_gbp) as org_tcv_first_7days_gbp
    from org_tcv_daily
        inner join org_first_order_dates
            on org_tcv_daily.organization_id = org_first_order_dates.organization_id
    where
        org_tcv_daily.reporting_date >= org_first_order_dates.first_order_date
        and org_tcv_daily.reporting_date < dateadd(
            day, 7,
            org_first_order_dates.first_order_date
        )
    group by org_tcv_daily.organization_id

),

org_tcv_first_30d as (

    select
        org_tcv_daily.organization_id,
        sum(org_tcv_daily.tcv_usd) as org_tcv_first_30days_usd,
        sum(org_tcv_daily.tcv_gbp) as org_tcv_first_30days_gbp
    from org_tcv_daily
        inner join org_first_order_dates
            on org_tcv_daily.organization_id = org_first_order_dates.organization_id
    where
        org_tcv_daily.reporting_date >= org_first_order_dates.first_order_date
        and org_tcv_daily.reporting_date < dateadd(
            day, 30,
            org_first_order_dates.first_order_date
        )
    group by org_tcv_daily.organization_id

),

org_tcv_first_56d as (

    select
        org_tcv_daily.organization_id,
        sum(org_tcv_daily.tcv_usd) as org_tcv_first_56days_usd,
        sum(org_tcv_daily.tcv_gbp) as org_tcv_first_56days_gbp
    from org_tcv_daily
        inner join org_first_order_dates
            on org_tcv_daily.organization_id = org_first_order_dates.organization_id
    where
        org_tcv_daily.reporting_date >= org_first_order_dates.first_order_date
        and org_tcv_daily.reporting_date < dateadd(
            day, 56,
            org_first_order_dates.first_order_date
        )
    group by org_tcv_daily.organization_id

),

org_tcv_first_90d as (

    select
        raw_tcv.organization_id,
        sum(raw_tcv.tcv_gbp) as org_tcv_first_90days_gbp,
        sum(
            case
                when raw_tcv.reporting_type = 'mdm'
                    then raw_tcv.tcv_gbp
            end
        ) as org__mdm__tcv_first_90days_gbp,
        sum(
            case
                when raw_tcv.reporting_type = 'laptop_config'
                    then raw_tcv.tcv_gbp
            end
        ) as org__laptop_config__tcv_first_90days_gbp,
        sum(
            case
                when
                    raw_tcv.reporting_type in (
                        'store_and_reuse_fee',
                        'store_and_reuse_customer_owned_storage_fee',
                        'store_and_reuse_customer_owned_fee'
                    )
                    then raw_tcv.tcv_gbp
            end
        ) as org__store_and_reuse__tcv_first_90days_gbp
    from raw_tcv
        inner join org_first_order_dates
            on raw_tcv.organization_id = org_first_order_dates.organization_id
    where
        raw_tcv.reporting_date >= org_first_order_dates.first_order_date
        and raw_tcv.reporting_date < dateadd(
            day, 90,
            org_first_order_dates.first_order_date
        )
    group by raw_tcv.organization_id

),

organization_opportunity as (

    select
        organization_id,
        hofy_opportunity_owner,
        final_deal_target_amount_gbp,
        referral_partner_account_id,
        referral_partner_organization_name,
        contract_signed_date,
        close_date
    from {{ ref('int_deel_it_organization_new_customer_opportunities') }}

),

organization_activation_status as (

    select
        organization_id,
        is_currently_inactive
    from {{ ref('int_deel_it_organization_activations') }}
    where is_latest_date_month

),

addon_meta as (

    select
        id,
        name,
        is_premium
    from {{ ref('stg_deel_it_public__addons') }}

),

contract_settings as (

    select
        contract_settings.organization_id,
        contract_settings.acquisition_type as device_acquisition_type,
        contract_settings.rental_term as device_rental_term,
        contract_settings.payment_schema as device_rental_payment_schema,
        addon_meta.name as device_service_bundle_name,
        contract_settings.service_duration as device_service_length,
        coalesce(addon_meta.is_premium, false) as device_service_has_loaner,
        contract_settings.service_payment_schema as device_service_payment_schema,
        contract_settings.extended_warranty as device_has_extended_warranty,
        contract_settings.warranty_payment_schema as device_warranty_payment_schema
    from {{ ref('stg_deel_it_public__contract_settings') }} as contract_settings
        left join addon_meta
            on contract_settings.service_bundle_id = addon_meta.id
    where
        contract_settings.parent_product_category = 'devices'
        and contract_settings.hardware_policy_id is null

),

contract_summary as (

    select
        organization_id,
        count(id) as count_contracts,
        case
            when sum(case when bundle_type = 'bundled' then 1 else 0 end) > 0
                then 'bundled'
            else 'unbundled'
        end as customer_starting_terms_type
    from {{ ref('int_deel_it_contracts') }}
    group by organization_id

),

terms_history as (

    select
        organization_id,
        created_at,
        updated_at,
        term_and_condition_id,
        row_number() over (partition by organization_id order by created_at desc) as rn_latest_terms_and_conditions,
        row_number() over (partition by organization_id order by created_at asc) as rn_first_terms_and_conditions
    from {{ ref('stg_deel_it_public__organization_term_and_conditions') }}

),

organization_terms as (

    select
        organization_id,
        max(case when rn_latest_terms_and_conditions = 1 then term_and_condition_id end) as latest_term_id,
        max(case when rn_first_terms_and_conditions = 1 then term_and_condition_id end) as first_term_id
    from terms_history
    group by organization_id

),

terms as (

    select
        id as term_and_condition_id,
        name
    from {{ ref('stg_deel_it_public__term_and_conditions') }}

),

organization_asset_counts as (

    select
        organization_id,
        number_of_assets,
        number_of_devices,
        number_of_assets_uploaded,
        number_of_devices_uploaded
    from {{ ref('int_deel_it_organization_asset_counts') }}

),

organization_assets_added_last_6m as (

    select
        organization_id,
        sum(number_of_devices_added) as number_of_devices_added_last_6m
    from {{ ref('int_deel_it_organization_asset_counts_by_month') }}
    where date_month >= dateadd(month, -6, current_date())
    group by organization_id

),

self_signup_sizes as (

    select
        original_size,
        mapped_size
    from {{ ref('stg_seeds__deel_it_self_signup_size_map') }}

),

pursuits as (

    select
        organization_id,
        pursuit_started_date
    from {{ ref('int_deel_it_organization_pursuits') }}

),

hofy_agent as (

    select
        organization_id,
        count(*) as devices_with_hofy_agent_installed
    from {{ ref('stg_deel_it_public__hosts') }}
    where agent_installed
    group by organization_id

),

cohorts as (

    select
        organization_id,
        cohort_start_date
    from {{ ref('int_deel_it_cohorts') }}

),

final as (

    select
        raw_organizations.id,
        raw_organizations.deel_uuid,
        raw_organizations.deel_it_ready as is_deel_it_ready,
        raw_organizations.deel_last_updated_at,
        raw_organizations.id_deprecated,
        raw_organizations.partner_organization_id,
        raw_organizations.organization_name,
        raw_organizations.organization_type,
        raw_organizations.status,
        raw_organizations.created_at,
        cohorts.cohort_start_date,
        cast(raw_organizations.created_at as date) as created_date,
        raw_organizations.customer_since,
        contract_summary.customer_starting_terms_type,
        organization_opportunity.hofy_opportunity_owner,
        org_first_order_dates.first_order_date,
        org_first_order_dates.first_order_plus_3_months,
        coalesce(accounts.handover_date, dateadd(month, 3, org_first_order_dates.first_order_date)) as handover_date,
        raw_organizations.currency,
        raw_subscriptions.mdm_enabled,
        raw_subscriptions.mdm_count,
        raw_subscriptions.mdm_fee_amount,
        raw_subscriptions.mdm_fee_currency,
        raw_organizations.device_config_required,
        raw_organizations.laptop_config_fee_amount,
        raw_organizations.laptop_config_fee_currency,
        raw_organizations.credit_limit_amount,
        raw_organizations.credit_limit_currency,
        raw_organizations.welcome_packs_enabled,
        raw_organizations.service_desk_enabled,
        coalesce(contract_summary.count_contracts, 0) as count_all_contracts,
        coalesce(user_count.count_managers, 0) as count_managers,
        coalesce(user_count.count_managers_logged_in, 0) as count_managers_logged_in,
        coalesce(user_count.count_managers_logged_in_more_then_once, 0) as count_managers_logged_in_more_then_once,
        coalesce(user_count.count_all_users, 0) as count_all_users,
        coalesce(user_count.count_users_first_three_months, 0) as count_users_first_three_months,
        coalesce(user_count.count_equipped_users, 0) as count_equipped_users,
        div0(org_tcv.org_tcv_all_time_gbp, user_count.count_equipped_users) as tcv_gbp_per_user_equipped,
        coalesce(org_tcv.org_tcv_all_time_usd, 0) as org_tcv_all_time_usd,
        coalesce(org_tcv.org_tcv_all_time_gbp, 0) as org_tcv_all_time_gbp,
        coalesce(org_tcv_first_56d.org_tcv_first_56days_usd, 0) as org_tcv_first_56days_usd,
        coalesce(org_tcv_first_7d.org_tcv_first_7days_gbp, 0) as org_tcv_first_7days_gbp,
        coalesce(org_tcv_first_30d.org_tcv_first_30days_gbp, 0) as org_tcv_first_30days_gbp,
        coalesce(org_tcv_first_56d.org_tcv_first_56days_gbp, 0) as org_tcv_first_56days_gbp,
        coalesce(org_tcv_first_90d.org_tcv_first_90days_gbp, 0) as org_tcv_first_90days_gbp,
        coalesce(org_tcv_first_90d.org__mdm__tcv_first_90days_gbp, 0) as org__mdm__tcv_first_90days_gbp,
        coalesce(org_tcv_first_90d.org__laptop_config__tcv_first_90days_gbp, 0) as org__laptop_config__tcv_first_90days_gbp,
        coalesce(org_tcv_first_90d.org__store_and_reuse__tcv_first_90days_gbp, 0) as org__store_and_reuse__tcv_first_90days_gbp,
        organization_opportunity.final_deal_target_amount_gbp,
        round(
            div0(
                coalesce(org_tcv_first_90d.org_tcv_first_90days_gbp, 0),
                organization_opportunity.final_deal_target_amount_gbp
            ),
            2
        ) as first_90_days_pct_of_target,
        case
            when raw_organizations.id = 'b157266e-9909-4a81-b890-49580129f3e3'
                then 'Deel'
            when raw_organizations.partner_organization_id = '13e45ed4-7b25-429f-bdda-5245914655eb'
                then 'Deel API'
            when organization_opportunity.referral_partner_organization_name = 'Deel - Referral Partner'
                then 'Deel Referral'
            else 'Not Deel'
        end as deel_customer_type,
        raw_organizations.id = 'b157266e-9909-4a81-b890-49580129f3e3' as is_deel,
        raw_organizations.default_payment_type,
        organization_opportunity.referral_partner_account_id,
        organization_opportunity.referral_partner_organization_name,
        organization_activation_status.is_currently_inactive,
        pursuits.pursuit_started_date,
        organization_opportunity.contract_signed_date,
        organization_opportunity.close_date as opportunity_close_date,
        organization_asset_counts.number_of_assets,
        organization_asset_counts.number_of_devices,
        organization_assets_added_last_6m.number_of_devices_added_last_6m,
        organization_asset_counts.number_of_assets_uploaded,
        organization_asset_counts.number_of_devices_uploaded,
        contract_settings.device_acquisition_type,
        contract_settings.device_rental_term,
        contract_settings.device_rental_payment_schema,
        contract_settings.device_service_bundle_name,
        contract_settings.device_service_length,
        contract_settings.device_service_has_loaner,
        contract_settings.device_service_payment_schema,
        contract_settings.device_has_extended_warranty,
        contract_settings.device_warranty_payment_schema,
        first_terms.name as first_terms_and_conditions_name,
        latest_terms.name as latest_terms_and_conditions_name,
        coalesce(user_count.count_laptop_equipped_users, 0) as count_laptop_equipped_users,
        raw_organizations.is_self_sign_up,
        self_signup_sizes.mapped_size as company_size_segment,
        hex_encode(md5(cast(raw_organizations.id as string))) as id_to_md5_to_hex,
        raw_organizations.host_agent_enabled,
        hofy_agent.devices_with_hofy_agent_installed,
        raw_organizations.rental_cancellation_discount,
        user_count.count_dse_completed_users,
        accounts.domain as domain,
        raw_organizations.byod_activation_fee_amount,
        raw_organizations.byod_activation_fee_currency,
        raw_organizations.byod_storage_fee_amount,
        raw_organizations.byod_storage_fee_currency
    from raw_organizations
        left join org_account_map
            on raw_organizations.id = org_account_map.organization_id
        left join accounts
            on org_account_map.account_id = accounts.id
        left join org_first_order_dates
            on raw_organizations.id = org_first_order_dates.organization_id
        left join user_count
            on raw_organizations.id = user_count.organization_id
        left join org_tcv
            on raw_organizations.id = org_tcv.organization_id
        left join org_tcv_first_7d
            on raw_organizations.id = org_tcv_first_7d.organization_id
        left join org_tcv_first_30d
            on raw_organizations.id = org_tcv_first_30d.organization_id
        left join org_tcv_first_56d
            on raw_organizations.id = org_tcv_first_56d.organization_id
        left join org_tcv_first_90d
            on raw_organizations.id = org_tcv_first_90d.organization_id
        left join organization_opportunity
            on raw_organizations.id = organization_opportunity.organization_id
        left join organization_activation_status
            on raw_organizations.id = organization_activation_status.organization_id
        left join organization_asset_counts
            on raw_organizations.id = organization_asset_counts.organization_id
        left join organization_assets_added_last_6m
            on raw_organizations.id = organization_assets_added_last_6m.organization_id
        left join contract_summary
            on raw_organizations.id = contract_summary.organization_id
        left join contract_settings
            on raw_organizations.id = contract_settings.organization_id
        left join organization_terms
            on raw_organizations.id = organization_terms.organization_id
        left join terms as first_terms
            on organization_terms.first_term_id = first_terms.term_and_condition_id
        left join terms as latest_terms
            on organization_terms.latest_term_id = latest_terms.term_and_condition_id
        left join self_signup_sizes
            on raw_organizations.size = self_signup_sizes.original_size
        left join pursuits
            on raw_organizations.id = pursuits.organization_id
        left join hofy_agent
            on raw_organizations.id = hofy_agent.organization_id
        left join cohorts
            on raw_organizations.id = cohorts.organization_id
        left join raw_subscriptions
            on raw_organizations.id = raw_subscriptions.organization_id

)

select *
from final
