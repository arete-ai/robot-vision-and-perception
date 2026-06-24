# robot-vision-and-perception

# Robotics and Computer Vision Lab Projects

This repository contains a collection of practical assignments and lab projects. The projects range from low-level image processing and camera calibration to full vision-based robot control using a UR5e cobot.

## Project Overview

The repository is structured around three main topics:

### 1. Camera Calibration (C++ / OpenCV)
This module provides a C++ application that calibrates a digital camera using a standard checkerboard pattern. It extracts the corners from multiple images, calculates the intrinsic camera matrix and distortion coefficients, and outputs the undistorted images. 
- **Core file:** `main.cpp`
- **Dependencies:** C++, OpenCV

### 2. Door Segmentation and Feature Extraction (MATLAB)
This was a lab assignment focused on 2D image measurement. The goal was to detect the four corners of a door in an image, which is the first step for calculating the relative pose of the camera. The script handles:
- Image preprocessing (contrast adjustment and binomial low-pass filtering for noise reduction)
- Edge detection and segmentation
- Using the Hough Transform to find the vertical and horizontal line segments of the door gap
- Calculating the intersections of these lines to classify and extract the exact coordinates of the four corners
- **Core file:** `Testat_Janus_Kloecker.m`
- **Dependencies:** MATLAB, Image Processing Toolbox

### 3. Vision-Based Pick and Place (MATLAB / RoboDK)
This project implements a complete pipeline for an automated pick-and-place task. It takes image data from an Azure Kinect / Intel RealSense camera to detect and locate colored blocks (red, green, and blue) placed randomly in a workspace. A MATLAB script runs the image processing to determine the object coordinates and then sends movement and gripper commands to a UR5e robot simulated in RoboDK.
- **Core files:** `main.mlx`, `ur5e_station.rdk`
- **Dependencies:** MATLAB, RoboDK
