{% macro english_characters_only(col_name) %}
regexp_replace(
    translate(
        {{col_name}},
        'ÀÁÂÃÄÅĀĂĄàáâãäåấảảāăąắÈÉÊËĒĔĖĘĚèéêëềếệễēĕểėęěÌÍÎÏĨĪĮIıìíîïịĩīįÒÓÔÕÖØŌŎŐỐòóôồớọõờơơốöøōŏőÙÚÛÜŨŪŬŮŰŲùúứûụüũūŭưůűųÇĆČçĐďđĢĞğĤĥĴĵĶķŁłĽľŃŇŅņÑñŊŋŌŏŐØøŘřŚŜŞŠşšŤťŢţÝŸŶýÿŷŹŻŽźżžằỹẢẫþňẩợƏǔửỌẻǎặəŕčðạỷțǐßổữỳủầİỡỄậộựśȧỗỉừÞởẳẨỏẦ',
        'AAAAAAAAAaaaaaaaaaaaaaEEEEEEEEEeeeeeeeeeeeeeeIIIIIIIIiiiiiiiiiOOOOOOOOOOooooooooooooooooUUUUUUUUUUuuuuuuuuuuuuuCCCcDddGGgHhJjKkLLLLNNNnNnNnOoOOoRrSSSSssTtTtYYYyyyZZZzzzayAabnaoeuuOeaaercaaytiBouyuaIoEaousaoiupoaAoA'
    ),
    'æ|Æ|œ|Œ|Ế̉',
    'ae|AE|oe|OE|E'
)
{% endmacro %}
