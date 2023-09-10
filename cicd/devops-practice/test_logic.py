from app import get_current_time

def test_time_format():
    time_str = get_current_time()
    assert len(time_str) == 19  # Формат YYYY-MM-DD HH:MM:SS