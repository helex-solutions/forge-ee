#!/usr/bin/env python3
"""Run with: python3 -m unittest scripts/cda/test_make_teeth.py"""
import base64
import importlib.util
import unittest
from pathlib import Path

SPEC = importlib.util.spec_from_file_location('teeth', Path(__file__).with_name('make-teeth.py'))
teeth = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(teeth)

ONE = base64.b64encode(b'\xff\xd8\xff one').decode()
TWO = base64.b64encode(b'\xff\xd8\xff two').decode()


def line(name, data, kind='jpg'):
    return f"$('.{name}').attr('src', 'data:image/{kind};base64,{data}');\n"


class TeethTest(unittest.TestCase):
    def test_the_list_is_what_the_published_stylesheets_give(self):
        self.assertEqual(teeth.manifest(teeth.read()), teeth.OUTPUT.read_text(encoding='utf-8'))

    def test_a_picture_written_twice_is_one(self):
        found = teeth.pictures(line('tooth-image-11', ONE) * 2, 'x')
        self.assertEqual({'tooth-image-11': ('jpeg', ONE)}, found)

    def test_two_pictures_for_one_place_are_a_conflict(self):
        with self.assertRaisesRegex(ValueError, 'two pictures'):
            teeth.pictures(line('tooth-image-11', ONE) + line('tooth-image-11', TWO), 'x')

    def test_a_line_that_is_not_read_is_an_error(self):
        for text in (line('tooth-image-19', ONE), line('logo', ONE), "$('.tooth-image-11').attr('src', picture);"):
            with self.assertRaisesRegex(ValueError, 'a way this does not read'):
                teeth.pictures(text, 'x')

    def test_the_bytes_must_be_the_picture_they_are_called(self):
        big = base64.b64encode(b'\xff\xd8\xff' + bytes(teeth.MAX_BYTES)).decode()
        for text in (line('tooth-image-11', ONE, 'png'), line('tooth-image-11', big)):
            with self.assertRaisesRegex(ValueError, 'no picture'):
                teeth.pictures(text, 'x')


if __name__ == '__main__':
    unittest.main()
