-- dim_deel_engage_ats_job_postings

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats','engage']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['post.job_postings_id', 'pub.job_board_id']) }} as unique_key,
        post.job_postings_id,
        pub.job_board_id,
        jb.type_enum as job_board_type,
        jb.status_enum as job_board_status,
        cp.title as career_page_title,
        cp.is_primary as is_career_page_primary,
        post.created_by_hris_organization_user_id,
        post.updated_by_hris_organization_user_id,
        post.organization_id,
        post.application_form_id,
        post.job_id,
        st.state_slug as job_posting_current_state,
        post.published_at,
        post.title,
        post.richtext_description,
        post.is_visible_on_career_page,
        post.is_compensation_visible,
        post.created_at,
        post.deleted_at
    from {{ ref('stg_deel_ats__job_postings') }} as post
        left join {{ ref('stg_deel_ats__job_posting_publications') }} as pub
            on post.job_postings_id = pub.job_posting_id
        left join {{ ref('stg_deel_ats__job_posting_publication_states') }} as st
            on pub.current_state_id = st.job_posting_publication_states_id
        left join {{ ref('stg_deel_ats__job_boards') }} as jb
            on pub.job_board_id = jb.job_board_id
        left join {{ ref('stg_deel_ats__career_page_settings') }} as cp
            on jb.career_page_setting_id = cp.career_page_settings_id
)

select *
from final
