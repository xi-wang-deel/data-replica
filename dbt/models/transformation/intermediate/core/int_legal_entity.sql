-- int_legal_entity.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with gp_integrations as (
    select
        hi.integration_id,
        pay_groups_mapping.value:legalEntityId as legal_entity_id,
        hi.settings['onboardingGPPlugin']['isEnabled']::boolean as is_gp_plugin_enabled,
        min(iff(is_gp_plugin_enabled = true, hi.created_at, null)) over (partition by legal_entity_id) as gp_plugin_enabled_at
    from {{ ref('stg_deel_hr__integrations') }} as hi,
        table(flatten(input => parse_json(hi.settings['onboardingGPPlugin']['payGroupsMapping']), outer => true)) as pay_groups_mapping
    where legal_entity_id is not null
    qualify row_number() over (partition by legal_entity_id order by hi.created_at desc) = 1
),

credit_score as (
    select
        legal_entity_id,
        insurance_buyer_id,
        credit_score,
        credit_limit_currency,
        credit_limit,
        insurance_amount,
        created_at,
        updated_at
    from {{ ref('stg_deel_credit_control__entity_credit_profiles') }}
),

first_eor_msa_signatures as (

    select
        sld.client_legal_entity_id,
        min(ds.client_signed_at) as first_eor_msa_signed_at
    from {{ ref('stg_deel_public__document_signatures') }} as ds
        left join {{ ref('stg_deel_public__supporting_legal_documents') }} as sld
            on ds.document_signature_id = sld.signature_id
    where
        sld.type = 'MSA'
        and sld.domains::string like '%EOR%'
    group by 1

),

first_peo_csa_signatures as (

    select
        client_legal_entity_id,
        min(client_signed_at) as first_peo_csa_signed_at
    from {{ ref('stg_deel_public__contract') }}
    where
        contract_type = 'peo_csa'
        and client_signed_at is not null
    group by 1

),

peo_user_events_per_org as (

    select
        p.last_organization_id,
        ue.*
    from {{ ref('int_peo_user_events_pivoted') }} as ue
        left join {{ ref('int_profile') }} as p
            on ue.deel_profile_id = p.profile_id
    where
        ue.prism_resource_request_id is null -- Only get per-client events that don't pertain to Prism Resource Requests
        and p.last_organization_id is not null
    qualify row_number() over (partition by p.last_organization_id order by ue.services_selected_timestamp) = 1

),

first_peo_prospect_per_org as (

    select *
    from {{ ref('int_peo_prospects') }}
    where organization_id is not null
    qualify row_number() over (partition by organization_id order by created_at) = 1

),

deel_fin_account_factory_accounts_deduped as (
    select *
    from {{ ref('stg_deel_fin_account_factory__accounts') }}
    qualify row_number() over (partition by legal_entity_id order by status asc) = 1 --TODO: hotfix to unblock dag. ticket for real fix: https://letsdeel.atlassian.net/browse/DTP-297
),

payroll_entity as (
    select
        payroll_legal_entity_id,
        first_gp_cycle_start_date,
        first_gp_regular_cycle_start_date,
        first_eor_cycle_start_date,
        first_eor_regular_cycle_start_date,
        first_peo_cycle_start_date,
        first_peo_regular_cycle_start_date
    from {{ ref('int_payroll_entities_enriched') }}
),

payroll_type as (
    select
        payroll_legal_entity_id,
        case
            when (experience_type = 'GP' and is_soft_gp_enabled) then 'PAYROLL_CONNECT'
            when (experience_type = 'GP' and has_embedded_payroll_enabled) then 'US_PAYROLL'
            else experience_type
        end as payroll_type
    from {{ ref('stg_deel_employment__payroll_settings') }}
    /* An entity could have two or more active payroll settings.
        the qualify order by is_payroll_entity_setting_active is used to get the active settings.
        in case the entity only have non-active settings or only have active settings,
        all records will have the same payroll type therefore any record is suitable in the logic
    */
    qualify row_number() over (partition by payroll_legal_entity_id order by is_payroll_entity_setting_active desc) = 1
),

/*
    Mirroring logic in dim_organization.sql but adapted to entity level to get count of active contracts for CLIENT entities
 */
client_legal_active_contracts as (
    select
        aca.client_legal_entity_id,
        count(distinct aca.contract_id) as count_total_contracts_active,
        count(distinct iff(aca.contract_type_main = 'eor', aca.contract_oid, null)) as count_eor_contracts_active,
        count(distinct iff(aca.contract_type_group = 'milestone', aca.contract_oid, null)) as count_milestone_contracts_active,
        count(distinct iff(aca.contract_type_group = 'fixed', aca.contract_oid, null)) as count_fixed_contracts_active,
        count(distinct iff(aca.contract_type_group = 'payg', aca.contract_oid, null)) as count_payg_contracts_active,
        count(
            distinct iff(aca.contract_type_main = 'ic' and aca.is_shielded = true, aca.contract_oid, null)
        ) as count_shielded_contracts_active,
        count(distinct iff(aca.contract_type_group = 'hris', aca.contract_oid, null)) as count_hris_contracts_active,
        count(distinct iff(aca.contract_type_group = 'gp', aca.contract_oid, null)) as count_gp_contracts_active,
        count(distinct iff(aca.contract_type_group = 'peo', aca.contract_oid, null)) as count_peo_contracts_active,
        count(distinct iff(fc.eor_has_work_visa = true, aca.contract_oid, null)) as count_total_contracts_active_w_work_visa,
        count(distinct iff(fc.ic_is_premium_active = true, aca.contract_oid, null)) as count_total_contracts_active_w_premium,
        count(distinct iff(fec.has_mobility_management_fee_revenue = true, aca.contract_oid, null)) as count_eor_contracts_active_with_mobility,
        count(distinct iff(fc.contract_type = 'eor' and fc.is_hourly_compensation, aca.contract_oid, null))
            as count_hourly_eor_contracts_active,
        count(distinct iff(aca.is_usp_embedded_contract = true, aca.contract_oid, null)) as count_usp_contracts_active,
        count(distinct iff(aca.contract_type_group = 'hris' and not hp.is_app_experience_lightweight, aca.contract_oid, null)
        ) as count_hris_not_lw_contracts_active
    from
        {{ ref('int_contract_activity_daily') }} as aca
        inner join {{ ref('int_contracts') }} as fc
            on aca.contract_oid = fc.contract_oid
        left join {{ ref('int_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
        left join {{ ref('int_hris_profiles') }} as hp
            on fc.hris_profile_id = hp.hris_profile_id
    where
        to_char(aca.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and aca.is_month_last_day_or_now = 1
        and aca.is_active_on_date = true
    group by 1
),

/*
    Mirroring logic in dim_organization.sql but adapted to entity level to get count of active contracts for EOR entities
 */
eor_legal_active_contracts as (
    select
        eors.legal_entity_id,
        count(distinct aca.contract_id) as count_total_contracts_active,
        count(distinct iff(aca.contract_type_main = 'eor', aca.contract_oid, null)) as count_eor_contracts_active,
        count(distinct iff(fc.eor_has_work_visa = true, aca.contract_oid, null)) as count_total_contracts_active_w_work_visa,
        count(distinct iff(fec.has_mobility_management_fee_revenue = true, aca.contract_oid, null)) as count_eor_contracts_active_with_mobility,
        count(distinct iff(fc.contract_type = 'eor' and fc.is_hourly_compensation, aca.contract_oid, null))
            as count_hourly_eor_contracts_active
    from
        {{ ref('int_contract_activity_daily') }} as aca
        inner join {{ ref('int_contracts') }} as fc
            on aca.contract_oid = fc.contract_oid
        inner join {{ ref('int_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
        inner join {{ ref('int_eors') }} as eors
            on fec.eor_id = eors.eor_id
        left join {{ ref('int_hris_profiles') }} as hp
            on fc.hris_profile_id = hp.hris_profile_id
    where
        to_char(aca.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and aca.is_month_last_day_or_now = 1
        and aca.is_active_on_date = true
    group by 1
),

deel_expense_cards as (
    select
        legal_entity_id,
        iff(status = 'ACTIVE', true, false) as is_expense_card_enabled
    from {{ ref('stg_deel_expense_cards__legal_entities') }}
),

chosen_products as (
    select
        le.legal_entity_id,
        boolor_agg(trim(lf.value::varchar) = 'cor') as has_cor,
        boolor_agg(trim(lf.value::varchar) = 'mob') as has_mob,
        boolor_agg(trim(lf.value::varchar) = 'eor') as has_eor,
        boolor_agg(trim(lf.value::varchar) = 'ic') as has_ic,
        boolor_agg(trim(lf.value::varchar) = 'eng') as has_eng,
        boolor_agg(trim(lf.value::varchar) = 'peo') as has_peo,
        boolor_agg(trim(lf.value::varchar) = 'other') as has_other,
        boolor_agg(trim(lf.value::varchar) = 'gp') as has_gp,
        boolor_agg(trim(lf.value::varchar) = 'it') as has_it,
        boolor_agg(trim(lf.value::varchar) = 'usp') as has_usp,
        boolor_agg(trim(lf.value::varchar) = 'dhr') as has_dhr
    from {{ ref('stg_deel_public__legal_entities') }} as le,
        lateral flatten(input => le.product_codes) as lf
    group by 1
),

entity_management as (
    select
        em.legal_entity_id,
        em.first_activation_at
    from {{ ref('stg_deel_legal_entity__entity_management_product_activations') }} as em
    where em.status = 'ACTIVE'
),

peo_entities as (
    select distinct
        peoe.deel_entity_id,
        peoe.prism_client_id
    from {{ ref('stg_deel_peo__peo_clients') }} as peoe
),

/* CTEs to identify SGP and PAYGROUP entities from admin tags */
legal_entity_admin_tags as (
    select
        pat.organization_id,
        le.legal_entity_id,
        pat.tag_id
    from {{ ref('product_admin_tags') }} as pat
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on pat.organization_id = le.organization_id

    union all

    select
        le.organization_id,
        pat.legal_entity_id,
        pat.tag_id
    from {{ ref('product_admin_tags') }} as pat
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on pat.legal_entity_id = le.legal_entity_id
),

sgp_entities as (
    select distinct legal_entity_id
    from legal_entity_admin_tags
    where tag_id in ({{ sgp_tag_ids() }})
),

paygroup_entities as (
    select distinct legal_entity_id
    from legal_entity_admin_tags
    where tag_id in ({{ paygroup_tag_ids() }})
),

-- specific SGP payroll product named Deel P360
sgp_360_entities as (
    select distinct legal_entity_id
    from legal_entity_admin_tags
    where tag_id = '3099' --tag name: sgp 360 migrated
),

-- specific SGP payroll product named Deel PEx
sgp_express_entities as (
    select distinct legal_entity_id
    from legal_entity_admin_tags
    where tag_id = '2734' --tag name: sgp pe migrated
),

final as (
    select
        -- IDs
        le.legal_entity_id,
        le.legal_entity_uuid,
        le.organization_id,
        le.vat_id,
        cs.insurance_buyer_id,
        le.payroll_implementation_tracker_board_id,
        pe.prism_client_id,

        -- Strings
        le.name as legal_entity_name,
        le.legal_type,
        le.entity_type,
        le.registration_number,
        le.sic_number,
        le.country_code,
        le.province,
        le.city,
        le.street,
        le.zip,
        le.phone as phone_number,
        le.payment_method,
        cs.credit_score,
        cs.credit_limit_currency,
        le.postal_address_city,
        le.postal_address_country,
        le.postal_address_province,
        le.postal_address_street,
        le.postal_address_zip,
        le.handover_file_link,
        le.handover_status,
        le.handover_outcome,
        le.registration_status,
        coalesce(le.industry, le.industry_name) as industry,  -- can be auto-filled or provided by user
        le.industry_name as user_provided_industry,
        le.industry_category,
        le.division,
        fin_accounts.status as alviere_status,
        fin_accounts.status_reason as alviere_status_reason,
        iff(payroll_type.payroll_type is not null, payroll_type.payroll_type, 'NOT_AVAILABLE') as payroll_type,


        -- Numerics
        row_number() over (partition by le.organization_id order by le.created_at) as sequence_number_of_entity_per_org,
        cs.credit_limit,
        cs.insurance_amount,
        iff(
            fin_accounts.account_type = 'BUSINESS' and fin_accounts.status = 'ACTIVE',
            datediff('minutes', fin_accounts.created_at, fin_accounts.updated_at),
            null
        ) as alviere_approval_duration_mins,

        /* count of active contracts dimensions */
        coalesce(cac.count_total_contracts_active, eac.count_total_contracts_active, 0) as count_total_contracts_active,
        coalesce(cac.count_eor_contracts_active, eac.count_eor_contracts_active, 0) as count_eor_contracts_active,
        coalesce(cac.count_milestone_contracts_active, 0) as count_milestone_contracts_active,
        coalesce(cac.count_fixed_contracts_active, 0) as count_fixed_contracts_active,
        coalesce(cac.count_payg_contracts_active, 0) as count_payg_contracts_active,
        coalesce(cac.count_shielded_contracts_active, 0) as count_shielded_contracts_active,
        coalesce(cac.count_hris_contracts_active, 0) as count_hris_contracts_active,
        coalesce(cac.count_gp_contracts_active, 0) as count_gp_contracts_active,
        coalesce(cac.count_peo_contracts_active, 0) as count_peo_contracts_active,
        coalesce(cac.count_total_contracts_active_w_work_visa, eac.count_total_contracts_active_w_work_visa, 0)
            as count_total_contracts_active_w_work_visa,
        coalesce(cac.count_total_contracts_active_w_premium, 0) as count_total_contracts_active_w_premium,
        coalesce(cac.count_eor_contracts_active_with_mobility, eac.count_eor_contracts_active_with_mobility, 0)
            as count_eor_contracts_active_with_mobility,
        coalesce(cac.count_hourly_eor_contracts_active, eac.count_hourly_eor_contracts_active, 0) as count_hourly_eor_contracts_active,
        coalesce(cac.count_usp_contracts_active, 0) as count_usp_contracts_active,
        coalesce(cac.count_hris_not_lw_contracts_active, 0) as count_hris_not_lw_contracts_active,

        -- Booleans
        le.is_deel_shield,
        le.was_onboarded_with_existing_payroll_provider,
        coalesce(gp_doc.legal_entity_setting_id is not null, false) as is_gp_customer_deliverables_enabled,
        le.is_gp_expenses_enabled,
        coalesce(gi.is_gp_plugin_enabled, false) as is_gp_plugin_enabled,
        -- FE logic for missing info: https://github.com/letsdeel/admin/blob/eccd94bd4337b59eba95f8c39089c4260a567d2b/src/stores/OrganizationStore.ts,
        -- hasMissingDetailsLabel function
        le.vat_id is null or le.registration_number is null or base_org.industry is null as is_missing_information,
        pp.has_org_opted_in_ghq as has_org_opted_in_ghq_for_peo,
        le.is_registration_action_required,
        dec.is_expense_card_enabled,
        le.has_embedded_managed_experience_enabled,
        le.product_codes,
        le.is_use_address_as_business_address,
        cpr.has_cor,
        cpr.has_mob,
        cpr.has_eor,
        cpr.has_ic,
        cpr.has_eng,
        cpr.has_peo,
        cpr.has_other,
        cpr.has_gp,
        cpr.has_it,
        cpr.has_usp,
        cpr.has_dhr,
        coalesce(em.first_activation_at is not null, false) as is_entity_management_enabled,
        le.is_fx_config_enabled,
        sgp.legal_entity_id is not null as is_sgp_entity,
        paygroup.legal_entity_id is not null as is_paygroup_entity,
        sgp_360.legal_entity_id is not null as is_sgp_360,
        sgp_ex.legal_entity_id is not null as is_sgp_express,

        -- Timestamps
        gi.gp_plugin_enabled_at,
        le.created_at,
        le.updated_at,
        le.deleted_at,
        le.archived_at,
        gp_doc.created_at as gp_customer_deliverables_enabled_at,
        cs.created_at as credit_score_created_at,
        cs.updated_at as credit_score_updated_at,
        em.first_activation_at as entity_management_enabled_at,

        /*
            Payroll data at entity level
            One entity could have more than one payroll type (payroll settings)
        */
        payroll_entity.first_gp_cycle_start_date,
        payroll_entity.first_gp_regular_cycle_start_date,
        payroll_entity.first_eor_cycle_start_date,
        payroll_entity.first_eor_regular_cycle_start_date,
        payroll_entity.first_peo_cycle_start_date,
        payroll_entity.first_peo_regular_cycle_start_date,

        msa.first_eor_msa_signed_at,
        csa.first_peo_csa_signed_at,

        coalesce(ue.services_selected_timestamp, pp.services_selected_at) as services_selected_timestamp,
        coalesce(ue.ghq_started_timestamp, pp.ghq_started_at) as ghq_started_timestamp,
        coalesce(ue.ghq_submitted_timestamp, pp.ghq_submitted_at) as ghq_submitted_timestamp,
        coalesce(ue.ru_started_timestamp, pp.risk_underwriting_started_at) as ru_started_timestamp,
        coalesce(ue.ru_submitted_timestamp, pp.risk_under_writing_submitted_at) as ru_submitted_timestamp,
        pp.created_at as client_added_to_peo_prospect_tracker_timestamp,
        fin_accounts.created_at as alviere_start_at,
        fin_accounts.updated_at as alviere_updated_at

    from
        {{ ref('stg_deel_public__legal_entities') }} as le
        left join gp_integrations as gi
            on le.legal_entity_id = gi.legal_entity_id
        left join {{ ref('stg_deel_public__legal_entity_settings') }} as gp_doc
            on
                le.legal_entity_id = gp_doc.legal_entity_id
                and gp_doc.key = 'IS_GP_CUSTOMER_DELIVERABLES_ENABLED'
                and gp_doc.value
        left join {{ ref('base_organization') }} as base_org
            on le.organization_id = base_org.organization_id
        left join deel_fin_account_factory_accounts_deduped as fin_accounts
            on le.legal_entity_id = fin_accounts.legal_entity_id
        left join credit_score as cs
            on le.legal_entity_id = cs.legal_entity_id
        left join first_eor_msa_signatures as msa
            on le.legal_entity_id = msa.client_legal_entity_id
        left join first_peo_csa_signatures as csa
            on le.legal_entity_id = csa.client_legal_entity_id
        left join peo_user_events_per_org as ue
            on le.organization_id = ue.last_organization_id
        left join first_peo_prospect_per_org as pp
            on le.organization_id = pp.organization_id
        left join payroll_entity
            on le.legal_entity_id = payroll_entity.payroll_legal_entity_id
        left join payroll_type
            on le.legal_entity_id = payroll_type.payroll_legal_entity_id
        left join client_legal_active_contracts as cac
            on le.legal_entity_id = cac.client_legal_entity_id
        left join eor_legal_active_contracts as eac
            on le.legal_entity_id = eac.legal_entity_id
        left join deel_expense_cards as dec
            on le.legal_entity_id = dec.legal_entity_id
        left join chosen_products as cpr
            on le.legal_entity_id = cpr.legal_entity_id
        left join entity_management as em
            on le.legal_entity_id = em.legal_entity_id
        left join peo_entities as pe
            on le.legal_entity_id = pe.deel_entity_id
        left join sgp_entities as sgp
            on le.legal_entity_id = sgp.legal_entity_id
        left join paygroup_entities as paygroup
            on le.legal_entity_id = paygroup.legal_entity_id
        left join sgp_360_entities as sgp_360
            on le.legal_entity_id = sgp_360.legal_entity_id
        left join sgp_express_entities as sgp_ex
            on le.legal_entity_id = sgp_ex.legal_entity_id
)

select *
from final
