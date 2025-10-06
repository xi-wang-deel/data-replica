# stg_looker_deel__folders

{% docs stg_looker_deel__folders__content_metadata_id %}
The unique ID for the content metadata associated with the folder.
{% enddocs %}

{% docs stg_looker_deel__folders__folder_creator_id %}
The ID of the user who created the folder.
{% enddocs %}

{% docs stg_looker_deel__folders__folder_id %}
The unique ID of the folder.
{% enddocs %}

{% docs stg_looker_deel__folders__folder_category %}
The `folder_category` field classifies folders into specific categories based on their `folder_id` and properties. The classification is determined as follows:

- **users**: Folders with `folder_id = '2'`
- **embed users**: Folders with `folder_id = '3'`
- **embed groups**: Folders with `folder_id = '4'`
- **personal**: Folders that are either personal folders (`is_personal = true`) or descendants of personal folders (`is_personal_descendant = true`)
- **shared**: All other folders that do not meet the above criteria
{% enddocs %}

{% docs stg_looker_deel__folders__folder_path %}
The Full directory path of the folder.
{% enddocs %}

{% docs stg_looker_deel__folders__folder_parent_id %}
The ID of the parent folder, if the folder is nested within another folder.
{% enddocs %}

{% docs stg_looker_deel__folders__can_create %}
Indicates if the current user can create new content within the folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__can_destroy %}
Indicates if the current user can delete the folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__can_edit_content %}
Indicates if the current user can edit the content within the folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__can_index %}
Indicates if the current user can index the folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__can_move_content %}
Indicates if the current user can move content within the folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__can_save_shared_space_as_embed_user %}
Indicates if the current user can save content to the shared space as an embed user (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__can_see_admin_spaces %}
Indicates if the current user can see admin spaces (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__can_show %}
Indicates if the current user can view the folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__can_update %}
Indicates if the current user can update the folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__child_count %}
The number of child folders contained within the folder.
{% enddocs %}

{% docs stg_looker_deel__folders__folder_name %}
The name of the folder.
{% enddocs %}

{% docs stg_looker_deel__folders__is_embed %}
Indicates if the folder is an embedded folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__is_embed_shared_root %}
Indicates if the folder is the root of the shared embedded space (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__is_embed_users_root %}
Indicates if the folder is the root of the users' embedded space (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__is_personal %}
Indicates if the folder is a personal folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__is_personal_descendant %}
Indicates if the folder is a descendant of a personal folder (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__is_shared_root %}
Indicates if the folder is the root of the shared space (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__is_users_root %}
Indicates if the folder is the root of the users' space (boolean).
{% enddocs %}

{% docs stg_looker_deel__folders__created_at %}
The timestamp when the folder was created.
{% enddocs %}

{% docs stg_looker_deel__folders___fivetran_synced %}
Indicates if the folder data is synced with Fivetran (boolean).
{% enddocs %}
