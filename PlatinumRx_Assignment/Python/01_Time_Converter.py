
# Convert minutes into human readable form


def convert_minutes(minutes):
    hours = minutes // 60
    remaining_minutes = minutes % 60

    if hours > 0:
        if hours == 1:
            return f"{hours} hr {remaining_minutes} minutes"
        else:
            return f"{hours} hrs {remaining_minutes} minutes"
    else:
        return f"{remaining_minutes} minutes"


print(convert_minutes(130))   # Output: 2 hrs 10 minutes
print(convert_minutes(110))   # Output: 1 hr 50 minutes
print(convert_minutes(45))    # Output: 45 minutes