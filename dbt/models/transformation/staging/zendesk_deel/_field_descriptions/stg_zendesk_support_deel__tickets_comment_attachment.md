# stg_zendesk_support_deel__tickets_comment_attachment

## IDs

{% docs stg_zendesk_support_deel__tickets_comment_attachment__attachment_id %}
Unique identifier of the attachment.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__ticket_comment_id %}
The ID of the ticket comment this attachment is linked to.
{% enddocs %}

## Strings

{% docs stg_zendesk_support_deel__tickets_comment_attachment__attachment_name %}
The name of the attachment file.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__content_url %}
The original URL where the attachment can be accessed.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__mapped_content_url %}
A transformed or mapped version of the content URL.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__content_type %}
The MIME type of the attachment (e.g., image/png, application/pdf).
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__malware_scan_result %}
Outcome of malware scan performed on the file (e.g., clean, flagged).
{% enddocs %}

## Numerics

{% docs stg_zendesk_support_deel__tickets_comment_attachment__attachment_size %}
File size of the attachment in bytes.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__attachment_width %}
The width of the attachment (for image files), in pixels.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__attachment_height %}
The height of the attachment (for image files), in pixels.
{% enddocs %}

## Booleans

{% docs stg_zendesk_support_deel__tickets_comment_attachment__is_inline %}
Indicates if the attachment was included inline within the comment body.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__is_deleted %}
True if the attachment has been deleted.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__is_malware_override %}
Indicates whether a manual override was applied to allow access to flagged files.
{% enddocs %}

## Timestamp

{% docs stg_zendesk_support_deel__tickets_comment_attachment__fivetran_synced %}
Timestamp of the last Fivetran sync for this record.
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_comment_attachment__synced_at %}
Timestamp of the last sync for this record.
{% enddocs %}