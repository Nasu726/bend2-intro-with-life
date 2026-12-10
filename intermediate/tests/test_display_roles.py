"""Ensure the learner can distinguish source code, commands and displayed data."""
from pathlib import Path
import re
import unittest

BOOK = Path(__file__).resolve().parents[1] / "Intermediate_Textbook.tex"
BOX = re.compile(r"\\begin\{(terminalbox|outputbox|databox)\}\{([^}\n]+)\}\n([\s\S]*?)\\end\{\1\}")
COMMAND = re.compile(r"^(?:bend(?: |$)|\./|python3 |node |env |BEND_LESSON_VALUE=|time )")
CODE = re.compile(r"\\begin\{lstlisting\}(\[[^\n]*\])?\n([\s\S]*?)\\end\{lstlisting\}")


class DisplayRolesTest(unittest.TestCase):
    def setUp(self):
        self.text = BOOK.read_text(encoding="utf-8")

    def test_only_source_listings_receive_numbers_and_captions(self):
        for options, body in CODE.findall(self.text):
            self.assertIn("caption=", options)
            self.assertNotIn("language={}", options)
            self.assertFalse(any(COMMAND.match(line) for line in body.splitlines()))
        self.assertIn(r"\renewcommand{\lstlistingname}{リスト}", self.text)
        self.assertIn(r"\lstdefinestyle{terminalplain}{language={},numbers=none,", self.text)

    def test_terminal_prompts_distinguish_input_from_output(self):
        boxes = BOX.findall(self.text)
        self.assertGreater(len(boxes), 80)
        for role, title, body in boxes:
            with self.subTest(role=role, title=title):
                lines = body.splitlines()
                if role == "terminalbox":
                    self.assertTrue(any(line.startswith("$ ") for line in lines))
                else:
                    self.assertFalse(any(line.startswith("$ ") for line in lines))
                for line in lines:
                    self.assertFalse(COMMAND.match(line), f"Unmarked command: {line}")
                    if line.startswith("$ "):
                        self.assertIsNotNone(COMMAND.match(line[2:]))

    def test_data_is_not_a_command_or_program(self):
        for data in ("BEND2-SAVE-1|c0|f1|END", "BEND2-GUI-1|20261029|0|199|END", '"version":1'):
            self.assertTrue(any(role == "databox" and data in body
                                for role, _, body in BOX.findall(self.text)))
        self.assertIn(r"\begin{lstlisting}[language=JavaScript,caption=", self.text)
        self.assertIn(r"\renewcommand{\chaptermark}[1]{\markboth{第\thechapter 章\ #1}{}}", self.text)


if __name__ == "__main__":
    unittest.main()
