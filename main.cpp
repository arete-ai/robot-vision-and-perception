#include <iostream>		// console input/output
#include <fstream>		// file reading/writing
#include <filesystem>

//include all necessary headers
#include <opencv2/core/core.hpp>		// core functionality	
#include <opencv2/highgui/highgui.hpp>	// needed to display images on screen
#include <opencv2/calib3d/calib3d.hpp>	// all functionalities for camera calibration
#include <opencv2/imgproc/imgproc.hpp>  // needed to convert colored images into grayscale images

using namespace cv;
using namespace std;

int main(int argc, const char* argv[])
{
	//Parameters;
	Size2i	image_size	= Size2i(640,480);
	Size2i	board_size	= Size2i(9,6);
	Size2f	square_size = Size2f(22.0f, 21.5f);

	//@TODO: ex.1
	//set your input path (where the images are) and the output folder (where you want the result to be saved)
	string  input_folder = 
	string  output_folder = 

	//Initialize all necessary variables
	vector<Point2f>				corners;								// vector of 2D float Points (stores the corner points of one image)
	vector<vector<Point2f>>		image_Points;							// vector of several vectors of 2D float Points (stores the corner points of all images)
	vector<vector<Point3f>>		object_Points;							// vector of several vectors of 3D float Points (stores the corner points of all images in 3D)

	vector<Mat>	image_Seq;
	vector<string> image_names;												// vector of Mat, which holds all original images

	Mat	intrinsic_matrix = Mat(3, 3, CV_32FC1, Scalar::all(0)); 		// camera calibration Matrix
	Mat	distortion_coeffs = Mat(1, 5, CV_32FC1, Scalar::all(0));		// Mat storing the 5 distortion coefficients k1,k2,p1,p2,k3

	vector<cv::Mat> rotation_vectors;									// vector of Rotation matrices for all images
	vector<cv::Mat> translation_vectors;								// vector of tranlation vectors for all images


	// ---------------------------------------------------------------------------------- 
	//
	// Load images from folder, find and store the chessboard corners for each image.
	//
	// ---------------------------------------------------------------------------------- 
	for (const auto & entry : filesystem::directory_iterator(input_folder))
	{
		string imageFileName = entry.path().filename();
		image_names.push_back(imageFileName);
		Mat image = imread(input_folder + imageFileName);
		    if (image.empty())
				{
					cout << "Failed to load image:" << imageFileName << endl;
					return -1;
				}
		
		//@TODO: ex.2a
		//@TODO: ex.2b, 6a
		//find chessboard corners
		bool patternfound = 
		if (!patternfound || corners.size()!= board_size.width*board_size.height)
		{
			cout << "Can not find chessboard corners in image " << imageFileName  << ", please take image out of dataset!\n";
			exit(1);
		}
		else
		{
	

		}
		//@TODO: ex.2c
		

		image_Points.push_back(corners);
		image_Seq.push_back(image);
	}


	// ---------------------------------------------------------------------------------- 
	//
	// Initialize the 3D coordinates of the corners in the chessboard coordinate system
	//
	// ----------------------------------------------------------------------------------   
	for (int i = 0; i < image_names.size() ; i++)
	{
		vector<Point3f> tempPointSet;
		for (int k = 0; k<board_size.height; k++)
		{
			for (int l = 0; l<board_size.width; l++)
			{
				//@TODO: ex.3
				// Assume that the chessboard is located on the x-y-plane     
				// The origin of the world coordinate is the top left corner of the chessboard       
				Point3f tempPoint;
				tempPoint.x = 
				tempPoint.y = 
				tempPoint.z = 
				tempPointSet.push_back(tempPoint);
			}
		}
		object_Points.push_back(tempPointSet);
	}

	// ---------------------------------------------------------------------------------- 
	//
	// Do the actual calibration
	//
	// ----------------------------------------------------------------------------------   

	//@TODO: ex.4
	
	//@TODO: ex.6c
	
	cout << "Calibration completed! \n";

	// ---------------------------------------------------------------------------------- 
	//
	// Let's do some Evaluation
	//
	// ----------------------------------------------------------------------------------   
	cout << "Starting evaluation of the results:" << endl;
	double total_err = 0.0;                       /* Sum of the mean error over pictures */
	double err = 0.0;                             /* Mean error of each picture   */


	cout << "Calibration error of each picture:" << endl;
	for (int i = 0; i < image_names.size() ; i++)
	{
		vector<Point3f> tempPointSet = object_Points[i];

		
		// Compute the theoretical projection of 3D points with the obtained intrinsic and extrinstric parameters of the camera  
		vector<Point2f>  image_points2;               // theoretical projections
		//@TODO: ex.5a



		//@TODO: ex.5b
		/* compute the error between new calculated projection points and the measured points */

	}
	cout << "Mean error of all pictures:" << total_err / image_names.size() << "pixel" << endl;
	cout << "Evaluation done!" << endl;


	// ---------------------------------------------------------------------------------- 
	//
	// Save the calibration result 
	//
	// ----------------------------------------------------------------------------------   

	ofstream fout(output_folder + "CalibrationResult.txt");  
	
	cout << "Starting saving calibration results" << endl;
	
	fout << "Intrinstic Matrix:" << endl;
	fout << intrinsic_matrix << endl;
	fout << "" << endl;
	fout << "Distortion coefficients:\n";
	fout << distortion_coeffs << endl;
	fout << "" << endl;
	fout << "Mean error of all pictures:" << total_err / image_names.size() << "pixel" << endl << endl;
	fout << "" << endl;

	cout << "Saving completed" << endl;

	// ---------------------------------------------------------------------------------- 
	//
	// Save the undistorted images 
	//
	// ----------------------------------------------------------------------------------   

	Mat mapx = Mat(image_size, CV_32FC1);
	Mat mapy = Mat(image_size, CV_32FC1);
	Mat R = Mat::eye(3, 3, CV_32F);
	cout << "Saving calibrated pictures" << endl;
	for (int i = 0; i < image_names.size() ; i++)
	{
		Mat newCameraMatrix = Mat(3, 3, CV_32FC1, Scalar::all(0));
		initUndistortRectifyMap(intrinsic_matrix, distortion_coeffs, R, intrinsic_matrix, image_size, CV_32FC1, mapx, mapy);
		Mat undistortedImage = image_Seq[i].clone();
		remap(image_Seq[i], undistortedImage, mapx, mapy, INTER_CUBIC);
		string imageFilename =  "undistorted_";
		imageFilename += image_names[i];
		imwrite(output_folder + imageFilename, undistortedImage);
	}


	cout << "DONE" << endl;
	return 0;
}


