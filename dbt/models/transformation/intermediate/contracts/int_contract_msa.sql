--int_contract_msa.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with contracts as (

    select *
    from {{ ref('stg_deel_public__contract') }}

),

ic_and_eor_msa as (

    select
        -- Only IC Shield MSA's have their own Contract ID's. Instead, use supporting_legal_document_id to generate unique key
        {{ dbt_utils.generate_surrogate_key(['csld.contract_id', 'sld.supporting_legal_document_id']) }} as msa_unique_key,
        csld.contract_id,
        shield_agreements.msa_contract_id as msa_contract_id,
        sld.supporting_legal_document_id as msa_document_id,
        case
            when shield_contracts.contract_id is not null then 'shield_msa'
            when c.contract_type = 'eor' then 'eor_msa'
        end as msa_type,
        {{ generate_admin_link('contract', 'c_shield.contract_oid') }} as msa_admin_dash_link,
        coalesce(sdt.name, t.name) as msa_template_name,
        sld.attachment is not null as msa_has_attachment,
        sld.effective_date as msa_effective_date,
        ds.contractor_signed_at as msa_deel_signed_at,
        ds.client_signed_at as msa_client_signed_at,
        msa_template_name in ('deel_shield_msa', 'deel_msa_v202208') as is_offboarding_fee_required,
        sld.created_at as msa_created_at,
        sld.updated_at as msa_updated_at
    from {{ ref('stg_deel_public__document_signatures') }} as ds
        left join {{ ref('stg_deel_public__supporting_legal_documents') }} as sld
            on ds.document_signature_id = sld.signature_id
        left join {{ ref('stg_deel_public__contract_supporting_legal_documents') }} as csld
            on sld.supporting_legal_document_id = csld.supporting_legal_document_id
        left join {{ ref('stg_deel_public__supporting_document_templates') }} as sdt
            on sld.document_template_id = sdt.supporting_document_template_id
        left join {{ ref('stg_deel_eor_experience__template_instances') }} as ti
            on sld.template_instance_id = ti.template_instance_id
        left join {{ ref('stg_deel_eor_experience__templates') }} as t
            on ti.template_id = t.template_id
        left join contracts as c
            on csld.contract_id = c.contract_id

        -- Joins to get Contract ID & Admin Dash Link for IC contracts only
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on csld.contract_id = shield_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_agreements') }} as shield_agreements
            on shield_contracts.shield_agreement_datum_id = shield_agreements.shield_agreement_id
        left join contracts as c_shield
            on shield_agreements.msa_contract_id = c_shield.contract_id

    where sld.type = 'MSA'
    qualify row_number() over (partition by csld.contract_id order by sld.effective_date desc) = 1

),

gp_and_peo_msa as (
    select
        -- GP and PEO MSA's do not have supporting_legal_document_id's. Instead, generate a key using contract_id
        {{ dbt_utils.generate_surrogate_key(['c1.contract_id','c2.contract_id']) }} as msa_unique_key,
        c1.contract_id,
        c2.contract_id as msa_contract_id,
        null as msa_document_id,
        c2.contract_type as msa_type,
        {{ generate_admin_link('contract', 'c2.contract_oid') }} as msa_admin_dash_link,
        null as msa_template_name,
        null as msa_has_attachment,
        c2.effective_date as msa_effective_date,
        c2.contractor_signed_at as msa_deel_signed_at,
        c2.client_signed_at as msa_client_signed_at,
        null as is_offboarding_fee_required,
        c2.created_at as msa_created_at,
        c2.updated_at as msa_updated_at
    from contracts as c1
        left join contracts as c2
            on c1.client_legal_entity_id = c2.client_legal_entity_id
    where
        (c1.contract_type = 'global_payroll' and c2.contract_type = 'gp_client_agreement')
        or (c1.contract_type = 'peo' and c2.contract_type = 'peo_csa')
    qualify row_number() over (partition by c1.contract_id order by c2.created_at desc) = 1
),

final as (

    select
        msa_unique_key,
        contract_id,
        msa_contract_id,
        msa_document_id,
        msa_type,
        msa_admin_dash_link,
        msa_template_name,
        msa_has_attachment,
        msa_effective_date,
        msa_deel_signed_at,
        msa_client_signed_at,
        is_offboarding_fee_required,
        msa_created_at,
        msa_updated_at
    from ic_and_eor_msa

    union all

    select
        msa_unique_key,
        contract_id,
        msa_contract_id,
        msa_document_id,
        msa_type,
        msa_admin_dash_link,
        msa_template_name,
        msa_has_attachment,
        msa_effective_date,
        msa_deel_signed_at,
        msa_client_signed_at,
        is_offboarding_fee_required,
        msa_created_at,
        msa_updated_at
    from gp_and_peo_msa

)

select *
from final
