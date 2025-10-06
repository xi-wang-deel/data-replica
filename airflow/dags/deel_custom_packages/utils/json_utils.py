from decimal import Decimal
import datetime
import json


# Custom JSON encoder to handle datetime objects
class CustomDataTypeEncoder(json.JSONEncoder):
    # Override the default method
    def default(self, obj):
        if isinstance(obj, (datetime.date, datetime.datetime)):
            return obj.isoformat()

        if isinstance(obj, Decimal):
            return float(obj)

        return super().default(obj)
