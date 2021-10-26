{{config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
)}}

select
    ji.id as issue_id,
    ji.created created_at,
    coalesce(spr.name, 'No Sprint') as sprint_name,
    fi.name as field_name,
    st.name as status_update,
    ifh.time as field_updated_at,
    ifh.is_active as update_is_active,
    ifh.value as field_value_updated, --to be erased post test
    fo.name as field_option_name,
    case
        when lower(ifh.field_id) in ('customfield_10026') then ifh.value
        else 0
    end as story_points_value
    from {{source('jira','issue')}} ji
    left join {{source('jira','issue_field_history')}} ifh
        on ji.id = ifh.issue_id
    left join {{source('jira','status')}} st  ------addeddddd
        on st.id = TRY_CAST(ifh.value as INTEGER)
    left join {{source('jira','field_option')}} fo
        on CAST(fo.id as int) = TRY_CAST(ifh.value as INTEGER)
    left join {{source('jira','field')}} fi
        on fi.id = ifh.field_id
    left join {{source('jira','issue_board')}} ib
        on ib.issue_id= ji.id
    left join {{source('jira','board')}} bo
        on bo.id= ib.board_id
    left join {{source('jira','sprint')}} spr
        on spr.board_id= bo.id
    left join {{source('jira','epic')}} epi
        on epi.key= ji.key

