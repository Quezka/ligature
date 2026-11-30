from ligature.demo import school_er


def test_logical_schema_as_text_and_pdf(services):
    from PySide6.QtWidgets import QApplication
    QApplication.instance() or QApplication([])
    from ligature.application.types import Dialect
    from ligature.presentation.main_window import _pdf
    from ligature.presentation.views.sql import logical_document, logical_text
    school_er(services.editor)
    schema = services.editor.schema(Dialect.STANDARD)
    text = logical_text(schema)
    assert any(line.count("(") == 1 and "_" in line for line in text.splitlines())
    assert _pdf(logical_document(schema, "School")).startswith(b"%PDF")
