"""Work directory for downloads and generated files (not committed)."""
import os
S = os.path.join(os.environ.get('EULAW_WORK', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'work')), '')
