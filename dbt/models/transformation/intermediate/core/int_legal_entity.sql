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
    from {{ ref('stg_deel_public__legal_entity_credit_scores') }}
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

final as (
    select
        -- IDs
        le.legal_entity_id,
        le.organization_id,
        le.vat_id,
        cs.insurance_buyer_id,

        -- Strings
        le.name as legal_entity_name,
        le.legal_type,
        le.entity_type,
        le.registration_number,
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
        fin_accounts.status as alviere_status,
        fin_accounts.status_reason as alviere_status_reason,
        iff(payroll_type.payroll_type is not null, payroll_type.payroll_type, 'NOT_AVAILABLE') as payroll_type,

        -- Numerics
        row_number() over (partition by le.organization_id order by le.created_at) as sequence_number_of_entity_per_org,
        cs.credit_limit,
        cs.insurance_amount,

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

        -- Timestamps
        gi.gp_plugin_enabled_at,
        le.created_at,
        le.updated_at,
        le.deleted_at,
        le.archived_at,
        gp_doc.created_at as gp_customer_deliverables_enabled_at,
        cs.created_at as credit_score_created_at,
        cs.updated_at as credit_score_updated_at,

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
        pp.created_at as client_added_to_peo_prospect_tracker_timestamp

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
)

select *
from final
