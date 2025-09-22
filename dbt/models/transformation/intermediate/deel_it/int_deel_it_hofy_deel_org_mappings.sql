-- int_deel_it_hofy_deel_org_mappings

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with hofy_orgs as (

    select *
    from {{ ref('int_deel_it_organizations_enriched') }}
    where hofy_organization_id not in (
        '0286cddd-c0f1-41f7-b1de-1bbf6e9a477e',
        'cc04b768-3712-4314-8d6d-fcf4821e612b',
        '1fae8915-cd50-4d93-a469-f5f2d9f3eac0',
        'd22f5c47-1e1c-4622-b740-5bf8e9a4719b',
        '053ef4f4-2994-4990-9368-4b16061bf616',
        '329f2bcf-0cfa-4ed0-b2c6-2b30702e67c0',
        'a7da9ece-8760-4587-a706-ec3944b35139',
        '51c3e7e0-333e-43e2-9829-250cca7c07eb',
        '026c76e1-d0d7-46ab-849b-763c13dab608',
        'f7e5d074-cd57-492f-ad50-621064a5804f',
        '166fc408-6824-4750-8fdc-0b3721b52ae0',
        '4659deb6-b758-408c-984b-aaf36e977bcb',
        '6ec9b21d-d238-444a-8483-d42cc452289b'
    )

),

deel_public_orgs as (

    select
        organization_id,
        organization_uuid,
        created_at,
        name,
        extracted_legal_company_name,
        extracted_domain,
        extracted_name
    from {{ ref('stg_deel_public__organizations') }}

),

many_to_many_exact_matches as (

    select
        hofy_orgs.hofy_organization_id,
        deel_public_orgs.organization_id,
        deel_public_orgs.organization_uuid,
        row_number() over (
            partition by hofy_orgs.hofy_organization_id
            order by deel_public_orgs.created_at desc
        ) as duplicate_rank
    from hofy_orgs
    /**
        For the join we want to say - if the org exists in both hofy and deel
        data and has the deel_organization_uuid then join on that. If we do not
        have a value for deel_organization_uuid then match on either email
        domain or organization name (or which there are two variants in deel
        public)
        **/
        inner join deel_public_orgs
            on
                hofy_orgs.deel_organization_uuid = deel_public_orgs.organization_uuid
                or (
                    hofy_orgs.deel_organization_uuid is null
                    and (
                        hofy_orgs.domain = deel_public_orgs.extracted_domain
                        or lower(hofy_orgs.organization_name) = lower(deel_public_orgs.extracted_name)
                        or lower(hofy_orgs.organization_name) = lower(deel_public_orgs.name)
                    )
                )

),

exact_matches as (

    select
        hofy_organization_id,
        organization_id,
        organization_uuid
    from many_to_many_exact_matches
    where
        duplicate_rank = 1
),

unmatched_hofy_orgs as (

    select
        hofy_organization_id,
        organization_name,
        lower(left(organization_name, 2)) as hofy_name_l2
    from hofy_orgs as h
    where not exists (
        select 1
        from exact_matches as e
        where e.hofy_organization_id = h.hofy_organization_id
    )

),

unmatched_deel_orgs as (

    select
        organization_id,
        organization_uuid,
        name,
        lower(left(name, 2)) as deel_name_l2
    from deel_public_orgs as d
    where not exists (
        select 1
        from exact_matches as e
        where
            e.organization_id = d.organization_id
            and e.organization_id is not null
    )

),

fuzzy_matching as (

    select
        unmatched_hofy_orgs.organization_name,
        unmatched_hofy_orgs.hofy_organization_id,
        unmatched_deel_orgs.organization_id,
        unmatched_deel_orgs.organization_uuid,
        unmatched_deel_orgs.name,
        editdistance(
            unmatched_hofy_orgs.organization_name,
            unmatched_deel_orgs.name
        ) as levenshtein_dist,
        jarowinkler_similarity(
            unmatched_hofy_orgs.organization_name,
            unmatched_deel_orgs.name
        ) as jw_dist
    from unmatched_hofy_orgs
        left join unmatched_deel_orgs
            on
                unmatched_hofy_orgs.hofy_name_l2
                = unmatched_deel_orgs.deel_name_l2

),

partial_matches as (

    select
        hofy_organization_id,
        organization_id,
        organization_uuid
    from fuzzy_matching
    where jw_dist >= 98
),

missing_matches as (

    select
        hofy_organization_id,
        hofy_organization_int_id as organization_id,
        hofy_organization_id as organization_uuid
    from hofy_orgs as h
    where
        not exists (
            select 1
            from exact_matches as e
            where e.hofy_organization_id = h.hofy_organization_id
        )
        and not exists (
            select 1
            from partial_matches as p
            where p.hofy_organization_id = h.hofy_organization_id
        )
),

org_id_map as (

    select
        hofy_organization_id,
        organization_id,
        organization_uuid,
        'exact' as match_type
    from exact_matches
    union all
    select
        hofy_organization_id,
        organization_id,
        organization_uuid,
        'partial' as match_type
    from partial_matches
    union all
    select
        hofy_organization_id,
        organization_id,
        organization_uuid,
        'unmatched' as match_type
    from missing_matches
    union all
    select
        hofy_organization_id,
        organization_id,
        organization_uuid,
        'manual' as match_type
    from {{ ref('deel_it_org_assignment') }}

),

country_to_region as (

    select
        alpha_2,
        deel_region,
        sub_region
    from {{ ref('stg_seeds_countries') }}

),

final as (

    select
        -- Mapping fields
        oid.hofy_organization_id,
        oid.organization_id,
        oid.organization_uuid,
        oid.match_type,

        -- Organization names and domains
        coalesce(dpo.name, ho.organization_name) as name,
        coalesce(dpo.extracted_domain, ho.domain) as extracted_domain,

        -- Hofy organization enriched fields
        ho.id_to_md5_to_hex,
        ho.hofy_organization_int_id,
        ho.id_deprecated,
        ho.partner_organization_id,
        ho.referral_partner_account_id,
        ho.organization_name,
        ho.organization_type,
        ho.status,
        ho.domain,
        ho.created_at,
        ho.created_date,
        ho.customer_since,
        ho.cohort_start_date,
        ho.customer_starting_terms_type,
        ho.default_payment_type,

        -- Business metrics
        ho.company_headcount_salesforce,
        ho.contract_signed_date,
        ho.opportunity_close_date,
        ho.pursuit_started_date,
        ho.handover_date,
        ho.first_order_date,
        ho.final_deal_target_amount_gbp,
        ho.first_90_days_pct_of_target,

        -- Device and MDM info
        ho.mdm_enabled,
        ho.mdm_count,
        ho.mdm_fee_amount,
        ho.mdm_fee_currency,
        ho.laptop_config_fee_amount,
        ho.laptop_config_fee_currency,
        ho.number_of_assets,
        ho.number_of_devices,
        ho.number_of_devices_added_last_6m,
        ho.number_of_assets_uploaded,
        ho.number_of_devices_uploaded,
        ho.device_acquisition_type,
        ho.device_rental_term,
        ho.device_rental_payment_schema,
        ho.device_service_bundle_name,
        ho.device_service_length,
        ho.device_service_has_loaner,
        ho.device_service_payment_schema,
        ho.device_has_extended_warranty,
        ho.device_warranty_payment_schema,

        -- Terms and conditions
        ho.first_terms_and_conditions_name,
        ho.latest_terms_and_conditions_name,

        -- User counts and metrics
        ho.count_all_contracts,
        ho.count_managers,
        ho.count_managers_logged_in,
        ho.count_managers_logged_in_more_then_once,
        ho.count_all_users,
        ho.count_users_first_three_months,
        ho.count_equipped_users,
        ho.count_laptop_equipped_users,
        ho.count_dse_completed_users,

        -- Financial metrics
        ho.currency,
        ho.credit_limit_amount,
        ho.credit_limit_currency,
        ho.tcv_gbp_per_user_equipped,
        ho.org_tcv_all_time_usd,
        ho.org_tcv_all_time_gbp,
        ho.org_tcv_first_56days_usd,
        ho.org_tcv_first_7days_gbp,
        ho.org_tcv_first_30days_gbp,
        ho.org_tcv_first_56days_gbp,
        ho.org_tcv_first_90days_gbp,
        ho.org__mdm__tcv_first_90days_gbp,
        ho.org__laptop_config__tcv_first_90days_gbp,
        ho.org__store_and_reuse__tcv_first_90days_gbp,

        -- Features and services
        ho.welcome_packs_enabled,
        ho.service_desk_enabled,
        ho.is_self_sign_up,
        ho.host_agent_enabled,
        ho.devices_with_hofy_agent_installed,
        ho.rental_cancellation_discount,
        ho.byod_activation_fee_amount,
        ho.byod_activation_fee_currency,
        ho.byod_storage_fee_amount,
        ho.byod_storage_fee_currency,

        -- Salesforce and ownership
        ho.hofy_opportunity_owner,
        ho.deel_customer_type,
        ho.is_deel,
        ho.referral_partner_organization_name,
        ho.is_currently_inactive,

        -- Deel IT specific
        ho.is_deel_it_ready,
        ho.deel_last_updated_at,

        -- Billing and subsidiary info
        ho.default_subsidiary_country_code,
        ho.default_subsidiary_registered_company_number,
        ho.default_subsidiary_id,
        ho.default_subsidiary_name,
        ho.default_subsidiary_country,
        ho.default_subsidiary_address,
        ho.default_subsidiary_post_code,

        -- Salesforce account details
        ho.has_salesforce_account,
        ho.hofy_salesforce_account_id,
        ho.hofy_account_owner,
        ho.onboarding_specialist_owner,
        ho.customer_success_owner,
        ho.account_executive_owner,
        ho.hofy_sales_territory,
        ho.account_website_domain,
        ho.cognism_id,
        ho.days_since_onboarded,
        ho.salesforce_account_classification,
        ho.industry_l1,
        ho.industry_l1_source,

        -- Calculated fields
        ho.org_has_duplicate_salesforce_accounts,
        ho.days_pursuit_to_signed,
        ho.days_pursuit_to_first_order,
        ho.days_signed_to_first_order,
        ho.has_device_config_requirements,
        ho.devices_requiring_config,
        ho.has_used_rentals,
        ho.device_has_extended_service,

        -- Geographic and segmentation
        cr.deel_region as region,
        cr.sub_region,
        case
            when ho.company_headcount_salesforce >= 1 and ho.company_headcount_salesforce <= 200 then 'SMB'
            when ho.company_headcount_salesforce >= 201 and ho.company_headcount_salesforce <= 2000 then 'MM'
            when ho.company_headcount_salesforce >= 2001 then 'ENT'
        end as account_company_segment,
        case
            when ho.company_headcount_salesforce >= 1 and ho.company_headcount_salesforce <= 50 then '1. Lower SMB: 1-50'
            when ho.company_headcount_salesforce >= 51 and ho.company_headcount_salesforce <= 200 then '2. Upper SMB: 51-200'
            when ho.company_headcount_salesforce >= 201 and ho.company_headcount_salesforce <= 2000 then '3. MM: 201-2000'
            when ho.company_headcount_salesforce >= 2001 then '4. Ent: 2000+'
            else 'No SF Data'
        end as account_company_size_segment
    from org_id_map as oid
        left join deel_public_orgs as dpo
            on oid.organization_id = dpo.organization_id
        left join hofy_orgs as ho
            on oid.hofy_organization_id = ho.hofy_organization_id
        left join country_to_region as cr
            on ho.default_subsidiary_country_code = cr.alpha_2
)

select * from final
