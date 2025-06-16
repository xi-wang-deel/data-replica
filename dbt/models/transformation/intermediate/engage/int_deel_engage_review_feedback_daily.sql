-- int_deel_engage_review_feedback_daily

{{
  config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with organization_users as (
    select
        hris_organization_user_id,
        organization_id
    from {{ ref('stg_deel_public__hris_organization_users') }}
),

feedback_base as (
    select
        feedback_id,
        approved_at,
        approved_by_hris_organization_user_id,
        approved_by_reviewer_hris_organization_user_at,
        rejected_by_reviewer_hris_organization_user_at,
        shared_at,
        shared_by_hris_organization_user_id,
        submitted_at,
        reviewer_hris_organization_user_id,
        created_at,
        created_by_hris_organization_user_id,
        type_slug
    from {{ ref('stg_deel_hr_suite__feedbacks') }}
),

unioned_actions as (

    -- Approvals
    select
        approved_at::date as action_date,
        'approval' as action_type,
        approved_by_hris_organization_user_id as user_id
    from feedback_base
    where
        approved_at is not null
        and approved_by_hris_organization_user_id is not null

    union all

    -- Reviewer Approvals
    select
        approved_by_reviewer_hris_organization_user_at::date as action_date,
        'reviewer_approval' as action_type,
        reviewer_hris_organization_user_id as user_id
    from feedback_base
    where
        approved_by_reviewer_hris_organization_user_at is not null
        and reviewer_hris_organization_user_id is not null

    union all

    -- Reviewer Rejections
    select
        rejected_by_reviewer_hris_organization_user_at::date as action_date,
        'reviewer_rejection' as action_type,
        reviewer_hris_organization_user_id as user_id
    from feedback_base
    where
        rejected_by_reviewer_hris_organization_user_at is not null
        and reviewer_hris_organization_user_id is not null

    union all

    -- Sharing
    select
        shared_at::date as action_date,
        'sharing' as action_type,
        shared_by_hris_organization_user_id as user_id
    from feedback_base where
        shared_at is not null
        and shared_by_hris_organization_user_id is not null

    union all

    -- Peer Nominations
    select
        created_at::date as action_date,
        'peer_nomination' as action_type,
        created_by_hris_organization_user_id as user_id
    from feedback_base
    where
        created_at is not null
        and created_by_hris_organization_user_id is not null

    union all

    -- Submissions
    select
        submitted_at::date as action_date,
        'submission' as action_type,
        reviewer_hris_organization_user_id as user_id
    from feedback_base
    where
        submitted_at is not null
        and reviewer_hris_organization_user_id is not null
),

actions_with_org as (
    select
        ua.action_date,
        ou.organization_id,
        ua.action_type,
        ua.user_id
    from unioned_actions as ua
        inner join organization_users as ou
            on ua.user_id = ou.hris_organization_user_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['action_date', 'organization_id']) }} as unique_key,
        action_date,
        organization_id,
        count(distinct case when action_type = 'approval' then user_id end) as count_users_approved_feedback,
        count(distinct case when action_type = 'reviewer_approval' then user_id end) as count_users_reviewer_approved_feedback,
        count(distinct case when action_type = 'reviewer_rejection' then user_id end) as count_users_reviewer_rejected_feedback,
        count(distinct case when action_type = 'sharing' then user_id end) as count_users_shared_feedback,
        count(distinct case when action_type = 'peer_nomination' then user_id end) as count_users_peer_nominated_feedback,
        count(distinct case when action_type = 'submission' then user_id end) as count_users_submitted_feedback
    from actions_with_org
    group by all
)

select * from final
