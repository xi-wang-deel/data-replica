{{ config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
) }}

select distinct
    ji.id as issue_id,
    ji.created as created_at,
    fi.name as field_name,
    st.name as status_update,
    ifh.time as field_updated_at,
    ifh.is_active as update_is_active,
    ifh.value as field_value_updated,
    fo.name as field_option_name,
    u.name as user_name
from -- noqa: PRS
    {{ source('jira','issue') }} as ji
    left join {{ source('jira','issue_field_history') }} as ifh
        on ji.id = ifh.issue_id
    left join {{ source('jira','status') }} as st
        on st.id = try_cast(ifh.value as int)
    left join {{ source('jira','field_option') }} as fo
        on cast(fo.id as int) = try_cast(ifh.value as int)
    left join {{ source('jira','field') }} as fi
        on fi.id = ifh.field_id
    left join {{ source('jira','issue_board') }} as ib
        on ib.issue_id = ji.id
    left join {{ source('jira','board') }} as bo
        on bo.id = ib.board_id
    left join {{ source('jira','sprint') }} as spr
        on spr.board_id= bo.id
    left join {{ source('jira','epic') }} as epi
        on epi.key = ji.key
    left join {{ source('jira','user') }} as u
        on u.id = ifh.author_id
where ji._fivetran_deleted = false

