-- int_deel_hr__data_change_request_fields

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    unique_key = 'data_change_approval_request_field_id',
    tags = ['deel_hr', 'hourly']
    )
}}

with
final as (
    select
        approval_requests.approval_request_id,
        approval_requests.approval_policy_id,
        details.value:"fieldName"::string as data_change_request_field
    from {{ ref('stg_deel_public__approval_requests') }} as approval_requests,
        table(flatten(INPUT => approval_requests.request_details)) as details
    where
        approval_requests.domain = 'data_change'
        and data_change_request_field is not null
    group by 1, 2, 3
)

select
    {{ dbt_utils.generate_surrogate_key(['final.data_change_request_field', 'final.approval_request_id']) }}
        as data_change_approval_request_field_id,
    final.approval_request_id,
    final.data_change_request_field
from final
    inner join {{ ref('stg_deel_public__approval_policies') }} as approval_policies
        on final.approval_policy_id = approval_policies.approval_policy_id
