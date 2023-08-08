-- stg_deel_public__dpa_agreement.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}


select

    -- IDs
    id as dpa_agreement_id,
    clientid as client_id,
    contractid as contract_id,
    contractorid as contractor_id,
    client_legal_entity_id,

    -- Strings
    status,
    idemnificationclause as idemnification_clause,
    clientrole as client_role,
    clientsignature as client_signature,
    contractorsignature as contractor_signature,
    rejectionreason as rejection_reason,
    version,

    -- Numerics

    -- Booleans

    -- Timestamps
    lastremindedtosignat as last_reminded_to_sign_at,
    clientsignedat as client_signed_at,
    contractorsignedat as contractor_signed_at,
    rejectedat as rejected_at,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at



    -- Semi-structured data
    -- we don't need the below json files in downstreams so no need to increase runtime. If needed, they can be added later.
    --dataitems as data_items,
    --datapersons as data_persons,
    --datacategories as data_categories,
    --datameasures as data_measures,

from {{ source('deel_public', 'dpaagreements') }}
where _fivetran_deleted = 'false' and deletedat is null

