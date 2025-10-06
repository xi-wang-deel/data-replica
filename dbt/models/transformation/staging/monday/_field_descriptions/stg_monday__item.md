# stg_monday__item

{% docs stg_monday__item__unique_key %}
Unique key of the table combined from board_id and id.
{% enddocs %}

{% docs stg_monday__item__board_id %}
The board's unique identifier.
{% enddocs %}

{% docs stg_monday__item__item_id %}
The item's unique identifier.
{% enddocs %}

{% docs stg_monday__item__parent_item_id %}
A subitem's parent item. If used for a parent item, it will return null.
{% enddocs %}

{% docs stg_monday__item__group_id %}
The group's unique identifier.	
{% enddocs %}

{% docs stg_monday__item__email %}
The item's email.	
{% enddocs %}

{% docs stg_monday__item__item_name %}
The item's name.	
{% enddocs %}

{% docs stg_monday__item__updated_at %}
The date the item was last updated.
{% enddocs %}

{% docs stg_monday__item__state %}
The item's state. Possible values include: active, all, archived, deleted.
{% enddocs %}

{% docs stg_monday__item__created_at %}
The item's creation date.
{% enddocs %}

{% docs stg_monday__item__creator_id %}
The unique identifier of the item's creator. Returns null if the item was created by default on the board.
{% enddocs %}

{% docs stg_monday__item___fivetran_deleted %}
Boolean flag provided by fivetran whenever a field is deleted from the source.
{% enddocs %}