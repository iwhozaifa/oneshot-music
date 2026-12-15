import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Palette: plum ink base, lavender accent. The cover art supplies the rest of the colour.
const ink = Color(0xFF121018);
const surface = Color(0xFF1D1A26);
const text = Color(0xFFF2EEF7);
const muted = Color(0xFF9A93A8);
const accent = Color(0xFFC9B6FF);

