-- fincrime_aml_scoring.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

-- Define the IC column names
{%-
    set ic_columns =
    [
        "score_duplicate_ic",
        "score_duplicate_client",
        "score_duplicate_eor",
        "score_client_kyc",
        "score_recent_contract",
        "score_contract_scope",
        "score_changed_name_after_kyc",
        "score_risky_withdrawal_method_added",
        "score_rfi",
        "score_many_withdrawal_methods",
        "score_beneficiary_name"
    ]
-%}

-- Define the Client column names
-- TODO: Include SCORE_DUPLICATE_CLIENT,
{%-
    set client_columns =
    [
        "score_first_invoice_review",
        "score_edd1_status",
        "score_edd2_status",
        "score_duplicate_ic",
        "score_duplicate_eor",
        "score_number_of_payment_methods",
        "score_client_kyc",
        "score_changed_name_after_kyc"
    ]
-%}

{% set scoring_columns = add_prefix_and_combine_string_lists(ic_columns, client_columns, 'ic.', 'c.') %}

{% set combined_columns_string = add_prefix_and_combine_string_lists(ic_columns, client_columns, 'ic.', 'c.', '_ic', '_client') %}

{% set columns_string = combined_columns_string | join(', ') %}

with ic_client_mapping as (
    select
        icmp.profile_id as contractor_profile_id,
        icmp.contract_id,
        cmp.profile_id as client_profile_id
    from
        {{ ref('base_profile_organization_contract_mapping') }} as icmp
        left join
            {{ ref('base_profile_organization_contract_mapping') }} as cmp
            on icmp.contract_id = cmp.contract_id
    where
        icmp.profile_type = 'contractor'
        and cmp.profile_type = 'client'
        and (icmp.profile_id is not null and cmp.profile_id is not null)
),

ic_client_unique_pairs_mapping as (
    select
        contractor_profile_id,
        client_profile_id,
        max(false) as is_blocked
    from
        ic_client_mapping
    group by
        contractor_profile_id,
        client_profile_id
)

select
    mp.contractor_profile_id,
    mp.client_profile_id,
    {{ columns_string }},
    {{ normalized_sum_of_columns(scoring_columns, 'normalized_aml_score', ["mp.is_blocked"]) }}
from
    {{ ref('fincrime_risk_scoring_contractor') }} as ic
    inner join
        ic_client_unique_pairs_mapping as mp
        on ic.profile_id = mp.contractor_profile_id
    inner join
        {{ ref('fincrime_risk_scoring_client') }} as c
        on c.profile_id = mp.client_profile_id
