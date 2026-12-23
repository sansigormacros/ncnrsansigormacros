#pragma TextEncoding="UTF-8"
#pragma rtFunctionErrors=1
#pragma rtGlobals=3 // Use modern global access method.
#pragma version=5.0
#pragma IgorVersion=7.00

//
//
//****************************
//
//

Menu "VSANS"
	"Initialize", Initialize_VSANS()
	"VSANS Help"
	"Help for These Menu Items", VSANS_Menu_Help()
	"-"
	"Main Control Panel", V_Redraw_MainPanel()
	"VCALC", VCALC_Panel()
	"VSANS Preferences", Show_VSANSPreferences_Panel()
	"Turn Laptop Mode ON", V_SetLaptopMode()
	"Load VSANS Polarization Reduction", V_PolarizationLoader()
	"-"
	SubMenu "Find Windows"
		"Data Catalog", DoWindow/F CatVSANSTable
		"Main Control Panel", V_Redraw_MainPanel()
		"Data Display", DoWindow/F VSANS_Data
	End
	"-"
	SubMenu "Data Panels"
		"Patch Beam Center XY", V_PatchDet_xyCenters_Panel()
		"Patch Detector Deadtime", V_PatchDetectorDeadtimePanel()
		"Patch Detector Calibration", V_PatchDetectorCalibrationPanel()
		"-"
		"Display Temperature Sensors", V_InitSensorGrapn()
		"-"
		"Show Mask for Averaging", V_Display_Four_Panels()
		"Show DIV Panels",V_Display_DIV_Panels()
		//		"Annular Binning",V_Annular_Binning()
		//		"Write Annular Data",V_Write1DAnnular()
		//		"Trim I(q) points",V_CombineDataGraph()
		"-"
		"Derive Beam Centers From Reference", V_DeriveBeamCenters()
//		"Derive Beam Centers From Open Beam Files", V_AutoBeamCenter()
		"-"
		"Back Detector Saturation", Vm_NumberSaturated()
		"Median Filter Back Det", pV_MedianFilterBack()
		"Subtract Read Noise", pV_SubtractReadNoiseBack()
		"Median+Read Noise", pV_MedianAndReadNoiseBack()
	End
	SubMenu "Nexus File Corrections"
		"Patch Denex Parameters", V_Patch_Denex_Parameters()
		"Correct Panel Offset (mm->cm)",V_Patch_PanelOffset_2026()
		"Correct Sample Thickness (mm->cm)", V_PatchSampleThickness()
//		"Patch New Denex Files 2026", V_Patch_Files_2026()
//		"Make Fake Denex Data", V_Make_Back_Detector_Denex()  // DENEX-TOFIX
		"-"
		// TODO UUID -- make this inoperational if UUID is being used (DONE)
		// and ?? write a way to update UUID?? (NOT DONE)
//		"Patch GroupID using CatTable", V_Patch_GroupID_catTable()		
			
//		"Patch Purpose using CatTable", V_Patch_Purpose_catTable()
//		"Patch Intent using CatTable", V_Patch_Intent_catTable()
//		"-"
		//		"Flip Lateral Offset",V_PatchDet_Offset()
		//		"Mark Lateral Flip Done",V_MarkLeftRightFlip_Done()
		//		"Mark Lateral Flip NOT Done",V_MarkLeftRightFlip_Not_Done()
		//		"Patch Detector Panel Gap",V_PatchDet_Gap()
		//		"Read Detetcor Panel Gap",V_ReadDet_Gap()
//		"Patch Detector Distance", V_PatchDet_Distance()
		"Patch XY Pixel Size (Mid,Fr)", V_Patch_XYPixelSize()
		"Patch XY Pixel Size (Back - CCD)", V_Patch_Back_XYPixelSize()
		"Patch Wavelength", V_Patch_Wavelength()
		"Patch Monochromator Type", V_Patch_MonochromatorType()
		"-"
		"Patch NumberOfGuides_SSD_Aperture ", V_Patch_Guide_SSD_Aperture()
		"Patch Beam Stop", V_Patch_BeamStop()
		"Patch Sample Aperture", V_Patch_SampleAperture2()
		"-"
//		"Batch Convert VSANS to Unlinked HDF",BatchConvert_VSANS_to_UnlinkedHDF()
		"Patch Data Start Time",V_Patch_DataStartTime()		//only to "fake" Denex time
		"Use Zero Point Tables?", V_UseZeroPointTables()
		"Visualize Adjusted Tubes", V_ShiftDetectorPanel()
	End
	SubMenu "File Tests"
		"Load High Res Read Noise Data"
		"-"
		"Copy_VCALC_to_VSANS_File", Copy_VCALC_to_VSANSFile()
		"-"
		"Read_Nexus with attributes", Read_Nexus_Xref() //this will read with attributes
		"Write_Nexus with attributes", Write_Nexus_Xref() //this will write out with attributes if read in by Read_Nexus_Xref
		"-"
		"Beam Center Panel", V_FindBeamCenter()
		"Save I(Q) as ITX", Vm_Write1DData_ITX()
		"-"
		"Recalculate Smearing Matrix", V_RecalcWeights()
		"Force qTrap Calculation", V_ForceQTrap()
		"Force Matrix Calculation", V_ForceMatrix()
		"-"
		"Detector Panel Count Report", pV_DetPanelCountReport()
		"Plot Dead Time Per Tube", V_PlotDeadTime()
		"-"
		"Quick Save WORK to 2D NXcanSAS", V_QuickSave_as_NXcanSAS2D()
		"Load+Display QxQy_ASCII DAT", V_LoadQxQy_ASCII_DAT_VSANS()
		"Load+Display 2D NXcanSAS", V_Display_2D_VSANS()
	End
	SubMenu "Event Mode"
		"Plot Event Stream per Panel", V_EventStream_by_Panel()
		"Differentiate One Panel", pV_Differentiate_onePanel()
		"Estimate Frame Overlap", V_EstFrameOverlap()
		"Insert Time Reset",V_InsertTimeReset()
	End
		//
		//		"Setup_VSANS_DIV_Struct"
		//		"Save_VSANS_DIV_Nexus"
		//		"Setup_VSANS_MASK_Struct"
		//		"Save_VSANS_MASK_Nexus"
		//		"-"
		//		"Dump_V_getFP"
		//		"Dump_V_getFP_Det"
		//		"Dump_V_getSTR"
		//		"Dump_V_getSTR_Det"
		//		"Fill_Nexus_V_Template"
		//		"Save_Nexus_V_Template"
		//		"Load_Nexus_V_Template"
		//		"-"
		//		"IgorOnly_Setup_VSANS_Struct"
		//		"IgorOnly_Save_VSANS_Nexus"
		//		"IgorOnly_Setup_SANS_Struct"
		//		"IgorOnly_Save_SANS_Struct"
	
	SubMenu "Polarization"
		"Scan for new cells", V_ScanCellParams()
		//		"Load 2D NXcanSAS",V_Load_2D_NXCS()
		"Load and Display 2D NXcanSAS", V_Display_2D_VSANS()
	End
	//	Submenu "Work File Operations"
	//		"Convert to WORK",V_Convert_to_Workfile()
	//		"Load Fake DIV Data"
	//		"DIV a work file",V_DIV_a_Workfile()
	//		"Load Fake MASK Data"
	//		"Correct Data",V_CorrectData()
	//	End
End

// to redraw the main panel if it is accidentally closed
Function V_Redraw_MainPanel()

	DoWindow/F Main_VSANS_Panel
	if(V_Flag == 0)
		Execute "Main_VSANS_Panel()"
	endif
End

// for VSANS Analysis -- use the qTrap integration which is more reliable, but slow
Function V_ForceQTrap()

	NVAR useTrap = root:Packages:NIST:USANSUseTrap
	useTrap = 1
	return (0)
End

// for VSANS Analysis -- use the matrix method, faster, but if it fails, force qtrap
//
Function V_ForceMatrix()

	NVAR useTrap = root:Packages:NIST:USANSUseTrap
	useTrap = 0
	return (0)
End

// Ask if zero point tables are to be used
// 1 = use the tables (calibration is assumed to be perfect)
// 0 = don't use tables (zero point is incorporated into the calibration table)
Proc V_UseZeroPointTables(useZeroPtTables)
	variable useZeroPtTables = 1

	Prompt useZeroPtTables, "1 = Use Tables, 0 = Don't use Tables"

	root:Packages:NIST:VSANS:Globals:gUseZeroPointTables=useZeroPtTables
EndMacro

Function V_PolarizationLoader()

	// be sure that the SANS reduction is loaded and compiles
	//	NCNR_SANSReductionLoader("Load NCNR SANS Reduction Macros")

	// then the polarization
	Execute/P "INSERTINCLUDE \"V_Include_Polarization\""; Execute/P "COMPILEPROCEDURES "
	BuildMenu "Macros"

	return (0)
End

////
//xMenu "SANS"
//	"Initialize"
//	"SANS Help"
//	"-"
//	"Main Control Panel",DoWindow/F Main_Panel
//	"SASCALC"
//	"-"
//	Submenu "Data Display"
//		"Show 2D SANS Data",DoWindow/F SANS_Data
//		"Show File Table",ShowCatWindow()
//	End
//	Submenu "Input Panels"
//		"Calculate Transmissions",CalcTrans()
//		"Build Reduction Protocols",ReductionProtocolPanel()
//		"Reduce Multiple Files",ReduceMultipleFiles()
//		"Patch Files",PatchFiles()
//		"1D Average",ShowAveragePanel()
//	End
//	Submenu "1-D Processing"
//		"Load and Plot 1D Data",Show_Plot_Manager()
//		"Open FIT Panel",OpenFITPanel()
//		"Sort and Combine data",ShowNSORTPanel()
////		"Subtract 1D Data Sets",OpenSubtract1DPanel()
//		"ReWrite Experimental Data",MakeDMPanel()		//,ReWrite1DData()	// SRK SEP10
//		"1D Arithmetic Panel",MakeDAPanel()
//		"ReBin 1D Data",OpenRebin()
//	End
//	Submenu "2-D Processing"
//		"2D Work file Math",Show_WorkMath_Panel()
//		"Tile Raw 2D files",Show_Tile_2D_Panel()
//		"Export 2D ASCII data",Export_RAW_Ascii_Panel()
//		"Bin QxQy Data to 1D",BinQxQy_to_1D()
//	End
//	Submenu "Event Processing"
//		"Event Mode Process Panel",Show_Event_Panel()
//		"Adjust Events",ShowEventCorrectionPanel()
//		"Create Custom Bins",Show_CustomBinPanel()
//		"-"
//		"Split Large File",SplitBigFile()
//		"Accumulate First Slice",AccumulateSlices(0)
//		"Add Current Slice",AccumulateSlices(1)
//		"Display Accumulated Slices",AccumulateSlices(2)
//	End
//	"-"
//	"NCNR Preferences",Show_Preferences_Panel()
//	"Feedback or Bug Report",OpenTracTicketPage()
//	"Open Help Movie Page",OpenHelpMoviePage()
//	"Check for Updates",CheckForLatestVersion()
////	Submenu "Utility Routines"
////		"Clear Work Folders"
////		"Clear Root Folder"
////	End
//End

Function VSANSHelp()

	DisplayHelpTopic/Z/K=1 "VSANS Data Reduction Documentation"
	if(V_flag != 0)
		DoAlert 0, "The VSANS Data Reduction Help file could not be found"
	endif
End

Function VSANS_Menu_Help()

	DisplayHelpTopic/Z/K=1 "VSANS Menu Items"
	if(V_flag != 0)
		DoAlert 0, "The VSANS Menu Items Help subtopic could not be found"
	endif
End

