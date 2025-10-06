-- base_api_calcom_deel__routing_form_responses

{{
  config(
    materialized = 'table',
    schema = 'calcom',
    tags = ['daily']
  )
}}

with forms as (
    select * from {{ ref('base_api_calcom_deel__routing_forms') }}
),

responses as (
    select * from {{ ref('stg_api_calcom_deel__routing_form_responses') }}
),

/* Some forms fields are drop downs and the form response captures the ID of the selected choice from the dropdown.
Therefore, we need to get from form metadata the mapping of the response chosen
*/
field_options_lookup as (
    select
        ff.form_id,
        ff.field_id,
        fo.value:id::string as field_option_id,
        fo.value:label::string as field_option_label
    from forms as ff
    left join lateral flatten(input => ff.field_options) as fo
),

responses_flattened as (
    select
        r.*,
        fr.key as field_id,
        coalesce(frv.value::string, nullif(fr.value:value::string, '')) as response -- answer to the question
    from responses as r
    left join lateral flatten(input => form_response) as fr
    -- some fields are multiselect
    left join lateral flatten(input => fr.value:value, outer => true) as frv -- keep the response even if the array is NULL
),

responses_enriched as (
    select
        rf.form_response_id as form_submission_id,
        rf.routed_to_booking_uid,
        rf.submitted_at,
        f.form_id,
        f.form_name,
        f.field_id,
        f.field_label,
        -- if the field is a dropdown, we need to map its value from field_options metadata
        lower(coalesce(fol.field_option_label, rf.response)) as response
    from responses_flattened as rf
        inner join forms as f
            on rf.form_id = f.form_id
            and rf.field_id = f.field_id
        -- map dropdown response to their value
        left join field_options_lookup as fol
            on rf.form_id = fol.form_id
            and rf.field_id = fol.field_id
            and rf.response = fol.field_option_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['form_submission_id', 'form_id', 'field_id']) }} as unique_key,
        form_submission_id,
        routed_to_booking_uid,
        form_id,
        form_name,
        submitted_at,
        field_id,
        field_label,
        -- aggregate dropdown field responses for the same field
        nullif(listagg(response, '; '), '') as response
    from responses_enriched
    group by all
)

select * from final
