#pragma TextEncoding="UTF-8"
#pragma rtFunctionErrors=1
#pragma rtGlobals=3 // Use modern global access method.
#pragma version=5.0
#pragma IgorVersion=7.00

//
// UPDATED for VSANS -
// June 2016  SRK
// more columns + improved handling Jan 2018
//
// included ANSTO sort panel from david m
//

// Adding columns to the table now means:
// 1-Make the wave in V_BuildCatVeryShortTable
// 2-Declare the wave in V_GetHeaderInfoToWave, and read/fill in the value
//

//
// TODO
// x- clean up and remove all of the references to other facilities, since they will not have VSANS modules
// x- add in more appropriate and some missing fields more useful to VSANS (intent, multiple beam centers, etc.)
// -- can I make the choice of columns customizable? There are "sets" of columns that are not used for
//    some experiments (magnetic, rotation, temperature scans, etc.) but are necessary for others.
// x- SortColumns operation may be of help in managing the long list of files to sort
//
// (DONE):
// x- clean up the list of files that now accumulates in the RawVSANS folder!!! Everything is there, including
//    files that are NOT RAW VSANS data (MASK and DIV, but these are HDF)
// x- WHY -- because if I PATCH anything, then re-run the catalog, the changes are NOT shown, since the
//    reader will go to the LOCAL copy first! So maybe I need to clear the folder out before I start the
//    file catalog
// x- maybe it's a good thing to wipe out the RawVSANS folder before an Experiment SAVE (to save a LOT of
//    space on disk and a potentially VERY long save
// x- see V_CleanOutRawVSANS() in V_Utilities_General for the start of this (this is now called in
//    V_BuildCatVeryShortTable(), the starting point for generating the table.)
//
// NEW for VSANS
// clear out the folders in the RawVSANS folder, otherwise any changes/patches written to disk
// will not be read in, the "bad" local copy will be read in.
// (DONE)
//  x- this *may* be a very slow operation. Warn users. Give them a choice to keep local copies. If
//     the "patched" values are written locally too, then maybe the update from disk is not needed.
//     But typically, I'd like to see that the disk version really did get updated...
// x- (NO)make a background task to periodically "kill" a few of the files? maybe too dangerous.
// x- (NO)change the V_GetHeaderInfoToWave function to allow "refreshing" of a single row, say after
//    a file has been patched - then the disk and local copies are in sync
//
// -- run a profiler on the catalog to see if there is an obvious place to speed up the process
//

Function catalogProfiler()

	V_BuildCatVeryShortTable()
End

//
//	SRK modified 30 JAN07 to include Rotation angle, Temperature, and B-field in the table (at the end)
//

//**************
// Vers 1.2 090401
//
// Procedures for creating the Catalog listings of the SANS datafiles in the folder
// specified by catPathName.
// Header information from each of the dataifles is organized in a table for
// easy identification of each file. CatVSANSTable is the preferred invocation,
// although CatVSNotebook and CatNotebook can also be used.
// Files in the folder that are not RAW SANS data are appended to the end of the listing.
//**************

//this main procedure does all the work, obtaining the folder path,
//parsing the filenames in the list and (dispatching) to write out the
//appropriate information to the growing (table) of data. V_GetHeaderInfoToWave() does the individual reads
Function V_BuildCatVeryShortTable()

	variable err
	variable t1 = ticks

	PathInfo catPathName
	if(v_flag == 0)
		err = V_PickPath() //sets the local path to the data (catPathName)
		if(err)
			Abort "no path to data was selected, no catalog can be made - use PickPath button"
		endif
	endif

	//
	// WaveList will list waves in the order that they were created - so at a first pass,
	// create the waves in the order that I want them in the table.
	// The user can rearrange the columns, but likely won't
	//
	DoWindow/F CatVSANSTable

	Make/O/T/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Filenames"
	Make/O/T/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Labels"
	Make/O/T/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:DateAndTime"
	Make/O/T/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent"
	Make/O/T/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Group_ID"
	Make/O/T/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:UUID"

	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Lambda"
	Make/O/T/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:nGuides"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntTime"

	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Transmission"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Thickness"

	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD_F"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts_F"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate_F"

	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD_M"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts_M"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate_M"

	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD_B"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts_B"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate_B"

	//	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:XCenter"
	//	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:YCenter"

	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:NumAttens"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:MCR" //added Mar 2008
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Pos" //added Mar 2010

	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RotAngle"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Temperature"
	Make/O/D/N=0 $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Field"

	WAVE/T Filenames   = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Filenames"
	WAVE/T Labels      = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Labels"
	WAVE/T DateAndTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:DateAndTime"
	//	WAVE SDD = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD"
	WAVE Lambda       = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Lambda"
	WAVE CntTime      = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntTime"
	WAVE Transmission = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Transmission"
	WAVE Thickness    = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Thickness"
	//	WAVE XCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:XCenter"
	//	WAVE YCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:YCenter"

	WAVE/T nGuides     = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:nGuides"
	WAVE   NumAttens   = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:NumAttens"
	WAVE   RotAngle    = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RotAngle"
	WAVE   Temperature = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Temperature"
	WAVE   Field       = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Field"
	WAVE   MCR         = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:MCR" //added Mar 2008
	WAVE   Pos         = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Pos"
	WAVE/T Intent      = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent"
	WAVE/T Purpose     = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose"
	WAVE   Group_ID    = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Group_ID"
	WAVE/T UUID     = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:UUID"


	if(V_Flag == 0)
		V_BuildTableWindow()
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:Lambda)=40
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:CntTime)=50
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:Transmission)=40
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:Thickness)=40
		//		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:XCenter)=40
		//		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:YCenter)=40
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:NumAttens)=30
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:RotAngle)=50
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:Field)=50
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:MCR)=50

		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:nGuides)=40
		ModifyTable width(root:Packages:NIST:VSANS:CatVSHeaderInfo:Pos)=30
		ModifyTable sigDigits(root:Packages:NIST:VSANS:CatVSHeaderInfo:Pos)=3 //to make the display look nice, given the floating point values from ICE
		ModifyTable sigDigits(root:Packages:NIST:VSANS:CatVSHeaderInfo:Lambda)=3 //may not work in all situations, but an improvement
		//		ModifyTable sigDigits(root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD)=5
		ModifyTable trailingZeros(root:Packages:NIST:VSANS:CatVSHeaderInfo:Temperature)=1
		ModifyTable sigDigits(root:Packages:NIST:VSANS:CatVSHeaderInfo:Temperature)=4

		ModifyTable width(Point)=0 //JUN04, remove point numbers - confuses users since point != run

		// (DONE)
		//  x- experimental hook with contextual menu
		//
		SetWindow kwTopWin, hook=V_CatTableHook, hookevents=1 // mouse down events

	endif

	// NEW for VSANS
	// clear out the folders in the RawVSANS folder, otherwise any changes/patches written to disk
	// will not be read in, the "bad" local copy will be read in for any subsequent operations.
	// (DONE)
	//  x- this *may* be a very slow operation. Warn users. Give them a choice to keep local copies? If
	//     the "patched" values are written locally too, then maybe the update from disk is not needed.
	//     But typically, I'd like to see that the disk version really did get updated...
	//
	//	V_CleanOutRawVSANS()
	// This will display a progress bar
	variable numToClean
	numToClean = V_CleanupData_w_Progress(0, 1)

	Print "Cleaned # files = ", numToClean
	Print "Cleanup time (s) = ", (ticks - t1) / 60.15
	variable cleanupTime = (ticks - t1) / 60.15

	//get a list of all files in the folder, some will be junk version numbers that don't exist
	string list, partialName, tempName
	string temp = ""
	list = IndexedFile(catPathName, -1, "????") //get all files in folder
	variable numitems, ii, ok

	numitems = ItemsInList(list, ";")
	variable sc          = 1
	NVAR     gLaptopMode = root:Packages:NIST:VSANS:Globals:gLaptopMode
	if(gLaptopMode == 1)
		sc = 0.7
	endif

	// show a progress bar for filling the file catalog
	variable indefinite  = 0
	variable useIgorDraw = 1
	NewPanel/N=ProgressPanel/W=(285 * sc, 111 * sc, 739 * sc, 193 * sc)
	ValDisplay valdisp0, win=ProgressPanel, pos={sc * 18, 32 * sc}, size={sc * 342, 18 * sc}, limits={0, numitems, 0}, barmisc={0, 0}
	ValDisplay valdisp0, win=ProgressPanel, value=_NUM:0
	DrawText 20 * sc, 24 * sc, "Refreshing file catalog... Please Wait..."

	if(indefinite)
		ValDisplay valdisp0, win=ProgressPanel, mode=4 // candy stripe
	else
		ValDisplay valdisp0, win=ProgressPanel, mode=3 // bar with no fractional part
	endif
	if(useIgorDraw)
		ValDisplay valdisp0, win=ProgressPanel, highColor=(49535, 1000, 1000) //(0,65535,0)
	endif
	Button bStop, win=ProgressPanel, pos={sc * 375, 32 * sc}, size={sc * 50, 20 * sc}, title="Stop"
	DoUpdate/W=ProgressPanel/E=1 // mark this as our progress window

	//loop through all of the files in the list, reading CAT/SHORT information if the file is RAW SANS
	string str, fullName
	variable lastPoint
	ii = 0

	Make/T/O/N=0 notRAWlist
	do

		//get current item in the list
		partialName = StringFromList(ii, list, ";")
		//get a valid file based on this partialName and catPathName
		tempName = V_FindValidFilename(partialName)

		if(cmpstr(tempName, "") == 0) //a null string was returned
			//write to notebook that file was not found
			//if string is not a number, report the error
			if(numtype(str2num(partialName)) == 2)
				str = "this file was not found: " + partialName + "\r\r"
				//Notebook CatWin,font="Times",fsize=12,text=str
			endif
		else
			//prepend path to tempName for read routine
			PathInfo catPathName
			FullName = S_path + tempName
			//make sure the file is really a RAW data file
			ok = V_CheckIfRawData(fullName)

			if(!ok)
				//write to notebook that file was not a RAW SANS file
				lastPoint = numpnts(notRAWlist)
				InsertPoints lastPoint, 1, notRAWlist
				notRAWlist[lastPoint] = tempname
			else
				//go write the header information to the Notebook
				V_GetHeaderInfoToWave(fullName, tempName)
			endif
		endif
		ii += 1

		ValDisplay valdisp0, win=ProgressPanel, value=_NUM:ii
		DoUpdate/W=ProgressPanel

	while(ii < numitems)

	KillWindow ProgressPanel

	//Now sort them all based on some criterion that may be facility dependent (aim is to order them as collected)
	V_SortWaves()

	//Append the files that are not raw files to the list
	V_AppendNotRAWFiles(notRAWlist)
	KillWaves/Z notRAWlist
	//
	Print "Total time (s) = ", (ticks - t1) / 60.15
	Print "Time per raw data file (without cleanup time) (s) = ", ((ticks - t1) / 60.15 - cleanupTime) / (numpnts(labels))
	// (don't use numpnts(notRawList) to normalize, these aren't all raw data files)
	//
	// clean out again, so that the file SAVE is not slow due to the large experiment size
	// (DONE) x- decide if this is really necessary (not necessary at this point)
	//
	//	V_CleanOutRawVSANS()


// set the global switch for UUID or GroupID (used later for transmission)
	NVAR gValidUUID = root:Packages:NIST:VSANS:Globals:gValidUUID
	if(strlen(UUID[0]) == 36)
		gValidUUID = 1
	endif

// remove the column not needed (tried to set width=0, but not allowed )
	if(gValidUUID)
//		ModifyTable width(Group_ID)=0 //JUNE 2026, hide GroupID
		RemoveFromTable Group_ID      //JUNE 2026, remove GroupID
	else
//		ModifyTable width(UUID)=0 //JUNE 2026, hide UUID
		RemoveFromTable UUID      //JUNE 2026, remove GroupID
	endif

	return (0)
End

//
// TODO:
//
// -- what else to add to the menu? (MSK and DIV now work)
// -- add directly to WORK files? (skip the "to WORK" button)
// x- "set" as some special file type, intent, use? (quick "patch" operations)
// -- "check" the reduction protocol for completeness?
//
// x- seems to not "let go" of a selection (missing the mouse up?)
//    (possibly) less annoying if I only handle mouseup and present a menu then.
//
// // new columns of PURPOSE and INTENT can have the values:
//   PURPOSE = Transmission, Scattering, He3
//   INTENT = Sample, Empty Cell, Blocked Beam, Open Beam, Standard, Alignment
//
//
Function V_CatTableHook(string infoStr)

	string event = StringByKey("EVENT", infoStr)

	variable ii

	string pathStr
	PathInfo catPathName
	pathStr = S_path

	//	Print "EVENT= ",event
	strswitch(event)
		case "mouseup": 
			//			Variable xpix= NumberByKey("MOUSEX",infoStr)
			//			Variable ypix= NumberByKey("MOUSEY",infoStr)
			//			PopupContextualMenu/C=(xpix, ypix) "yes;no;maybe;"

			//		determine which column has been selected
			// answers are:
			// column =   Intent.d;
			// column =   Purpose.d; (ignore the input if multiple columns are selected, revert to "Load")
			GetSelection table, CatVSANSTable, 2
			//			Print "column = ",S_selection

			if(cmpstr(S_selection, "Intent.d;") == 0)
				PopupContextualMenu "Change Intent;-;Sample;Empty Cell;Blocked Beam;Open Beam;Standard;Alignment;"

			elseif(cmpstr(S_selection, "Purpose.d;") == 0)
				PopupContextualMenu "Change Purpose;-;TRANSMISSION;SCATTERING;He3;"

			else
				PopupContextualMenu "Load RAW;Load MSK;Load DIV;-;Send to MRED;Print Header;"

			endif

			//			PopupContextualMenu "Load RAW;Load MSK;Load DIV;-;Send to MRED;"//Copy Run Number;"	//Paste Run Number;"

			WAVE/T Filenames = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Filenames"
			variable err
			strswitch(S_selection)
				case "Load RAW":
					GetSelection table, CatVSANSTable, 1
					//					Print V_flag, V_startRow, V_startCol, V_endRow, V_endCol
					Print "Loading " + FileNames[V_StartRow]
					err = V_LoadHDF5Data(FileNames[V_StartRow], "RAW")
					if(!err) //directly from, and the same steps as DisplayMainButtonProc(ctrlName)
						SVAR   hdfDF  = root:file_name // last file loaded, may not be the safest way to pass
						string folder = StringFromList(0, hdfDF, ".")

						// this (in SANS) just passes directly to fRawWindowHook()
						V_UpdateDisplayInformation("RAW") // plot the data in whatever folder type

						// set the global to display ONLY if the load was called from here, not from the
						// other routines that load data (to read in values)
						SVAR gLast = root:Packages:NIST:VSANS:Globals:gLastLoadedFile
						gLast = hdfDF

					endif
					break

				case "Load MSK":
					GetSelection table, CatVSANSTable, 1
					//					Print V_flag, V_startRow, V_startCol, V_endRow, V_endCol
					Print "Loading " + FileNames[V_StartRow]
					err = V_LoadHDF5Data(FileNames[V_StartRow], "MSK")

					break

				case "Load DIV":
					GetSelection table, CatVSANSTable, 1
					//					Print V_flag, V_startRow, V_startCol, V_endRow, V_endCol
					Print "Loading " + FileNames[V_StartRow]
					err = V_LoadHDF5Data(FileNames[V_StartRow], "DIV")

					break
				case "Send to MRED":
					//
					SVAR/Z numList = root:Packages:NIST:VSANS:Globals:MRED:gFileNumList
					if(SVAR_Exists(numList))
						GetSelection table, CatVSANSTable, 1
						for(ii = V_StartRow; ii <= V_endRow; ii += 1)
							//						Print "selected " + FileNames[ii]
							numList += fileNames[ii] + ","
						endfor
						// pop the menu on the mred panel
						V_MREDPopMenuProc("", 1, "")
					endif
					break
				case "Print Header":
					GetSelection table, CatVSANSTable, 1
					//					Print V_flag, V_startRow, V_startCol, V_endRow, V_endCol
					Print "Header Values in " + FileNames[V_StartRow]
					V_fVerifyImportantUnits(FileNames[V_StartRow])

					break
					
				// popups to modify the purpose or intent
				// Purpose -- Transmission;Scattering;He3;
				case "TRANSMISSION":
					WAVE/T purpose = root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReduction_Purpose(fileNames[ii], "TRANSMISSION")
					purpose[ii] = "TRANSMISSION" //update the table too
					break
				case "SCATTERING":
					WAVE/T purpose = root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReduction_Purpose(fileNames[ii], "SCATTERING")
					purpose[ii] = "SCATTERING" //update the table too
					break
				case "He3":
					WAVE/T purpose = root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReduction_Purpose(fileNames[ii], "He3")
					purpose[ii] = "He3" //update the table too
					break

				// Intent --  "Change Intent;-;Sample;Empty Cell;Blocked Beam;Open Beam;Standard;"
				case "Sample":
					WAVE/T intent = root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReductionIntent(fileNames[ii], "Sample")
					intent[ii] = "Sample" //update the table too
					break
				case "Empty Cell":
					WAVE/T intent = root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReductionIntent(fileNames[ii], "Empty Cell")
					intent[ii] = "Empty Cell" //update the table too
					break
				case "Blocked Beam":
					WAVE/T intent = root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReductionIntent(fileNames[ii], "Blocked Beam")
					intent[ii] = "Blocked Beam" //update the table too
					break
				case "Open Beam":
					WAVE/T intent = root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReductionIntent(fileNames[ii], "Open Beam")
					intent[ii] = "Open Beam" //update the table too
					break
				case "Standard":
					WAVE/T intent = root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReductionIntent(fileNames[ii], "Standard")
					intent[ii] = "Standard" //update the table too
					break
				case "Alignment":
					WAVE/T intent = root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent
					GetSelection table, CatVSANSTable, 1
					ii = V_StartRow
					V_writeReductionIntent(fileNames[ii], "Alignment")
					intent[ii] = "Alignment" //update the table too
					break
				//				case "Copy Run Number":
				//					//
				//
				//					GetSelection table,CatVSANSTable,1
				//					// get the run number (as a string) from the name and put it on the clipboard
				//					//Variable runNum = V_GetRunNumFromFile(item)
				//
				//					String str = V_GetRunNumStrFromFile(FileNames[V_StartRow])
				//					PutScrapText str
				//					break

				//				case "Paste Run Number":
				//					//
				//					GetSelection table,CatVSANSTable,1
				//					// get the run number from the name and put it on the clipboard
				//					//Variable runNum = V_GetRunNumFromFile(item)
				//					String pasteStr = GetScrapText()
				//					DoIgorMenu "Edit", "Paste"
				//					break
				default:
					// no default action
					break
			endswitch //popup selection
		default:
			// no default action
			break
	endswitch // event

	return 0
End

//appends the list of files that are not RAW SANS data to the filename wave (1st column)
//for display in the table. Note that the filenames column will now be longer than all other
//waves in the table
//
// skip this step if there are no files to tack on
Function V_AppendNotRAWFiles(WAVE/T w)

	if(numpnts(w) != 0)
		WAVE/T Filenames = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Filenames"
		variable lastPoint
		lastPoint = numpnts(Filenames)
		InsertPoints lastPoint, numpnts(w), Filenames
		Filenames[lastPoint, numpnts(Filenames) - 1] = w[p - lastPoint]
	endif
	return (0)
End

//
// this is called BEFORE the notRAWfiles are added to the fileNames wave
// so that the waves are still all the same length and can properly be sorted.
//
Function V_SortWaves()

	//	Wave/T GFilenames = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Filenames"
	////	Wave/T GSuffix = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Suffix"
	//	Wave/T GLabels = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Labels"
	//	Wave/T GDateTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:DateAndTime"
	////	Wave GSDD = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD"
	//	Wave GLambda = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Lambda"
	//	Wave GCntTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntTime"
	//	Wave GTotCnts = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts"
	//	Wave GCntRate = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate"
	//	Wave GTransmission = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Transmission"
	//	Wave GThickness = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Thickness"
	////	Wave GXCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:XCenter"
	////	Wave GYCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:YCenter"
	//
	//	Wave/T GNumGuides = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:nGuides"
	//	Wave GNumAttens = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:NumAttens"
	////	Wave GRunNumber = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RunNumber"
	////	Wave GIsTrans = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:IsTrans"
	//	Wave GRot = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RotAngle"
	//	Wave GTemp = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Temperature"
	//	Wave GField = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Field"
	//	Wave GMCR = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:MCR"		//added Mar 2008
	//	Wave GPos = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Pos"
	//	Wave/T GIntent = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent"
	//	Wave/T GPurpose = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose"
	//	Wave G_ID = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Group_ID"
	//
	//
	//// DONE
	//// x- the default sort is by SUFFIX, which does not exist for VSANS. So decide on a better key
	////     now, the sort is by FileName by default
	////	Sort GFilenames, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens,GRunNumber,GIsTrans,GRot,GTemp,GField,GMCR,GPos,gNumGuides
	//
	//	Sort GFilenames, GFilenames, GLabels, GDateTime,  GIntent, GPurpose, G_ID, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,GRot,GTemp,GField,GMCR,GPos,gNumGuides

	SetDataFolder root:Packages:NIST:VSANS:CatVSHeaderInfo:

	string list = WaveList("*", ",", "")
	string cmd

	list = list[0, strlen(list) - 2] //remove the trailing comma or "invalid column name" error

	sprintf cmd, "Sort Filenames, %s", list
	//	Print cmd			// For debugging

	Execute cmd

	SetDataFolder root:
	return (0)
End

//function to create the CAT/VSTable to display the header information
//this table is just like any other table
//
// TODO UUID -- need to decide whether to show Group_ID or UUID
// -- how to switch (and remove one of the wave names from the list)
//
Function V_BuildTableWindow()

	SetDataFolder root:Packages:NIST:VSANS:CatVSHeaderInfo:

	string list = WaveList("*", ",", "")
	string cmd

	list = list[0, strlen(list) - 2] //remove the trailing comma or "invalid column name" error

	sprintf cmd, "Edit %s", list
	//	Print cmd			// For debugging

	Execute cmd

	string name = "CatVSANSTable"
	DoWindow/C $name

	SetDataFolder root:

	//	Wave/T Filenames = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Filenames"
	//	Wave/T Labels = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Labels"
	//	Wave/T DateAndTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:DateAndTime"
	////	Wave SDD = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD"
	//	Wave Lambda = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Lambda"
	//	Wave CntTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntTime"
	//	Wave TotCnts = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts"
	//	Wave CntRate = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate"
	//	Wave Transmission = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Transmission"
	//	Wave Thickness = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Thickness"
	////	Wave XCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:XCenter"
	////	Wave YCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:YCenter"
	//
	//	Wave/T NumGuides = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:nGuides"
	//	Wave NumAttens = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:NumAttens"
	//	Wave RotAngle =  $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RotAngle"
	//	Wave Temperature = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Temperature"
	//	Wave Field= $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Field"
	//	Wave MCR = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:MCR"		//added Mar 2008
	//	Wave Pos = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Pos"
	//	Wave/T Intent = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent"
	//	Wave/T Purpose = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose"
	//	Wave Group_ID = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Group_ID"
	//
	//// original order, magnetic at the end
	////	Edit Filenames, Labels, DateAndTime, SDD, Lambda, CntTime, TotCnts, CntRate, Transmission, Thickness, XCenter, YCenter, NumAttens, RotAngle, Temperature, Field, MCR as "Data File Catalog"
	//// with numGuides
	////	Edit Filenames, Labels, DateAndTime, SDD, Lambda, numGuides, CntTime, TotCnts, CntRate, Transmission, Thickness, XCenter, YCenter, NumAttens, RotAngle, Temperature, Field, MCR, Pos as "Data File Catalog"

	//	Edit Filenames, Labels, DateAndTime,  Intent, Purpose, Group_ID, Lambda, numGuides, CntTime, TotCnts, CntRate, Transmission, Thickness, NumAttens, RotAngle, Temperature, Field, MCR, Pos as "Data File Catalog"

	return (0)
End

//reads header information and puts it in the appropriate waves for display in the table.
//fname is the full path for opening (and reading) information from the file
//which alreay was found to exist. sname is the file;vers to be written out,
//avoiding the need to re-extract it from fname.
Function V_GetHeaderInfoToWave(string fname, string sname)

	variable lastPoint, ctime, detcnt, cntrate

	WAVE/T GFilenames = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Filenames"
	//	Wave/T GSuffix = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Suffix"
	WAVE/T GLabels   = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Labels"
	WAVE/T GDateTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:DateAndTime"

	WAVE sdd_f = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD_F"
	WAVE sdd_m = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD_M"
	WAVE sdd_b = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD_B"

	WAVE GLambda  = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Lambda"
	WAVE GCntTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntTime"

	WAVE TotCnts_F = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts_F"
	WAVE CntRate_F = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate_F"
	WAVE TotCnts_M = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts_M"
	WAVE CntRate_M = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate_M"
	WAVE TotCnts_B = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts_B"
	WAVE CntRate_B = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate_B"

	WAVE GTransmission = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Transmission"
	WAVE GThickness    = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Thickness"
	//	Wave GXCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:XCenter"
	//	Wave GYCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:YCenter"
	WAVE/T GNumGuides = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:nGuides"
	WAVE   GNumAttens = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:NumAttens"
	//	Wave GRunNumber = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RunNumber"
	//	Wave GIsTrans = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:IsTrans"
	WAVE   GRot     = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RotAngle"
	WAVE   GTemp    = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Temperature"
	WAVE   GField   = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Field"
	WAVE   GMCR     = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:MCR"
	WAVE   GPos     = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Pos"
	WAVE/T GIntent  = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent"
	WAVE/T GPurpose = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose"
	WAVE   G_ID     = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Group_ID"
	WAVE/T GUUID = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:UUID"

	lastPoint = numpnts(GLambda)

	//filename
	InsertPoints lastPoint, 1, GFilenames
	GFilenames[lastPoint] = sname

	//	//read the file alphanumeric suffix
	//	// (DONE) x- this does not exist for VSANS - so is there an equivalent, or delete? ((delete))
	//	InsertPoints lastPoint,1,GSuffix
	//	GSuffix[lastPoint]="unknown"

	//read the counting time (integer)
	InsertPoints lastPoint, 1, GCntTime
	ctime               = V_getCount_time(fname)
	GCntTime[lastPoint] = ctime

	//read the file creation date (string)
	InsertPoints lastPoint, 1, GDateTime
	GDateTime[lastPoint] = V_getDataStartTime(fname)

	// read the sample.label text field (string)
	InsertPoints lastPoint, 1, GLabels
	GLabels[lastPoint] = V_getSampleDescription(fname)

	//read the reals
	//detector count and (derived) count rate
	detcnt  = V_getDet_IntegratedCount(fname, "FL")
	detcnt += V_getDet_IntegratedCount(fname, "FR")
	detcnt += V_getDet_IntegratedCount(fname, "FT")
	detcnt += V_getDet_IntegratedCount(fname, "FB")

	cntrate = detcnt / ctime
	InsertPoints lastPoint, 1, TotCnts_F
	TotCnts_F[lastPoint] = detcnt
	InsertPoints lastPoint, 1, CntRate_F
	CntRate_F[lastPoint] = cntrate

	detcnt  = V_getDet_IntegratedCount(fname, "ML")
	detcnt += V_getDet_IntegratedCount(fname, "MR")
	detcnt += V_getDet_IntegratedCount(fname, "MT")
	detcnt += V_getDet_IntegratedCount(fname, "MB")

	cntrate = detcnt / ctime
	InsertPoints lastPoint, 1, TotCnts_M
	TotCnts_M[lastPoint] = detcnt
	InsertPoints lastPoint, 1, CntRate_M
	CntRate_M[lastPoint] = cntrate

	detcnt  = V_getDet_IntegratedCount(fname, "B")
	cntrate = detcnt / ctime
	InsertPoints lastPoint, 1, TotCnts_B
	TotCnts_B[lastPoint] = detcnt
	InsertPoints lastPoint, 1, CntRate_B
	CntRate_B[lastPoint] = cntrate

	//Attenuators
	// (DONE) x- this is the "number" of the attenuator
	InsertPoints lastPoint, 1, GNumAttens
	GNumAttens[lastPoint] = V_getAtten_number(fname)

	//Transmission
	InsertPoints lastPoint, 1, GTransmission
	GTransmission[lastPoint] = V_getSampleTransmission(fname)

	//Thickness
	InsertPoints lastPoint, 1, GThickness
	GThickness[lastPoint] = V_getSampleThickness(fname)

	//	// (DONE) --  the x and y center have different meaning, since there are multiple panels
	//	// (DONE) -- remove the hard-wiring
	//	String detStr = "FL"
	//	//XCenter of beam on detector
	//	InsertPoints lastPoint,1,GXCenter
	//	GXCenter[lastPoint]=V_getDet_beam_center_x(fname,detStr)
	//
	//	// (DONE) --  the x and y center have different meaning, since there are multiple panels
	//	//YCenter
	//	InsertPoints lastPoint,1,GYCenter
	//	GYCenter[lastPoint]=V_getDet_beam_center_y(fname,detStr)

	//	 there are multiple distances to report
	//	//SDD
	InsertPoints lastPoint, 1, sdd_f
	sdd_f[lastPoint] = V_getDet_ActualDistance(fname, "FL")

	InsertPoints lastPoint, 1, sdd_m
	sdd_m[lastPoint] = V_getDet_ActualDistance(fname, "ML")

	InsertPoints lastPoint, 1, sdd_b
	sdd_b[lastPoint] = V_getDet_ActualDistance(fname, "B")

	//wavelength
	InsertPoints lastPoint, 1, GLambda
	GLambda[lastPoint] = V_getWavelength(fname)

	//Rotation Angle
	InsertPoints lastPoint, 1, GRot
	GRot[lastPoint] = V_getSampleRotationAngle(fname)

	//Sample Temperature
	// this reads sample:temperature which is the average temperature reading (may be affected by noise)
	InsertPoints lastPoint, 1, GTemp
	GTemp[lastPoint] = V_getSampleTemperature(fname)

	// TODO -- this is not yet implemented
	//Sample Field
	InsertPoints lastPoint, 1, GField
	GField[lastPoint] = -999

	// Monitor Count Rate
	InsertPoints lastPoint, 1, GMCR
	GMCR[lastPoint] = V_getBeamMonNormData(fname) / ctime //total monitor count / total count time

	// number of guides and sample position, only for NCNR (a string now)
	InsertPoints lastPoint, 1, GNumGuides
	GNumGuides[lastPoint] = V_getNumberOfGuides(fname)

	//
	//Sample Position (== number position in 10CB)
	// TODO JUL 2026 - missing field in file at startup -- try to catch
	// the error (both commands on the same line)
	Variable err = 0
	
	InsertPoints lastPoint, 1, GPos
	GPos[lastPoint] = str2num(V_getSamplePosition(fname)) ; err=GetRTError(1)
	
	if(err != 0)
		GPos[lastPoint] = NaN
	endif

	// Intent (text)
	InsertPoints lastPoint, 1, GIntent
	GIntent[lastPoint] = V_getReduction_intent(fname)

	// Purpose (text)
	InsertPoints lastPoint, 1, GPurpose
	GPurpose[lastPoint] = V_getReduction_purpose(fname)

	// group_id (sample)
	InsertPoints lastPoint, 1, G_ID
	G_ID[lastPoint] = V_getSample_groupID(fname)

	// UUid (sample)
	InsertPoints lastPoint, 1, GUUID
	GUUID[lastPoint] = V_getSample_UUID(fname)
	
	return (0)
End

// just to call the function to generate the panel
Proc V_Catalog_Sort()
	V_BuildCatSortPanel()
EndMacro

// [davidm] create CAT Sort-Panel
Function V_BuildCatSortPanel()

	// check if CatVSANSTable exists
	DoWindow CatVSANSTable
	if(V_flag == 0)
		DoAlert 0, "There is no File Catalog table. Use the File Catalog button to create one."
		return 0
	endif

	// bring CatSortPanel to front
	DoWindow/F CatSortPanel
	if(V_flag != 0)
		return 0
	endif

	print "Creating CAT Sort-Panel..."

	variable sc = 1

	NVAR gLaptopMode = root:Packages:NIST:VSANS:Globals:gLaptopMode

	if(gLaptopMode == 1)
		sc = 0.7
	endif

	NVAR gValidUUID = root:Packages:NIST:VSANS:Globals:gValidUUID

	//PauseUpdate
	NewPanel/W=(600 * sc, 360 * sc, 790 * sc, 730 * sc)/K=1 as "CAT - Sort Panel"
	DoWindow/C CatSortPanel
	ModifyPanel fixedSize=1, cbRGB=(42919, 53970, 60909)

	Button SortFilenamesButton, pos={sc * 25, 8 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Filenames"
	Button SortLabelsButton, pos={sc * 25, 38 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Labels"
	Button SortDateAndTimeButton, pos={sc * 25, 68 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Date and Time"
	Button SortIntentButton, pos={sc * 25, 98 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Intent"
	Button SortPurposeButton, pos={sc * 25, 128 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Purpose"
	if(gValidUUID)
		Button SortIDButton, pos={sc * 25, 158 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="UUID"	
	else
		Button SortIDButton, pos={sc * 25, 158 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Group ID"	
	endif
	Button SortLambdaButton, pos={sc * 25, 188 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Lambda"
	Button SortCountTimButton, pos={sc * 25, 218 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Count Time"
	Button SortSDDFButton, pos={sc * 25, 248 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="SDD F"
	Button SortCountRateFButton, pos={sc * 25, 278 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Count Rate F"
	Button SortMonitorCountsButton, pos={sc * 25, 308 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Monitor Counts"
	Button SortTransmissionButton, pos={sc * 25, 338 * sc}, size={sc * 140, 24 * sc}, proc=V_CatVSANSTable_SortProc, title="Transmission"

End

Proc V_CatVSANSTable_SortProc(ctrlName) : ButtonControl // added by [davidm]
	string ctrlName

	// check if CatVSANSTable exists
	DoWindow CatVSANSTable
	if(V_flag == 0)
		DoAlert 0, "There is no File Catalog table. Use the File Catalog button to create one."
		return
	endif

	// have to use function
	V_CatVSANSTable_SortFunction(ctrlName)

EndMacro

Function V_CatVSANSTable_SortFunction(string ctrlName) // added by [davidm]

	// still need to declare these to access notRaw files and to get count of length
	WAVE/T GFilenames = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Filenames"
	WAVE/T GLabels    = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Labels"

	//	Wave/T GDateTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:DateAndTime"
	////	Wave GSDD = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:SDD"
	//	Wave GLambda = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Lambda"
	//	Wave GCntTime = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntTime"
	//	Wave GTotCnts = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:TotCnts"
	//	Wave GCntRate = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:CntRate"
	//	Wave GTransmission = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Transmission"
	//	Wave GThickness = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Thickness"
	////	Wave GXCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:XCenter"
	////	Wave GYCenter = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:YCenter"
	//	Wave/T GNumGuides = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:nGuides"
	//	Wave GNumAttens = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:NumAttens"
	////	Wave GRunNumber = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RunNumber"
	////	Wave GIsTrans = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:IsTrans"
	//	Wave GRot = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:RotAngle"
	//	Wave GTemp = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Temperature"
	//	Wave GField = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Field"
	//	Wave GMCR = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:MCR"
	//	Wave GPos = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Pos"
	//	Wave/T GIntent = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Intent"
	//	Wave/T GPurpose = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Purpose"
	//	Wave G_ID = $"root:Packages:NIST:VSANS:CatVSHeaderInfo:Group_ID"

	// take out the "not-RAW-Files"
	variable fileCount   = numpnts(GFilenames)
	variable rawCount    = numpnts(GLabels)
	variable notRAWcount = fileCount - rawCount

	if(notRAWcount > 0)
		Make/T/O/N=(notRAWcount) notRAWlist
		notRAWlist[0, notRAWcount - 1] = GFilenames[p + rawCount]
		DeletePoints rawCount, notRAWcount, GFilenames
	endif

	// get the list
	SetDataFolder root:Packages:NIST:VSANS:CatVSHeaderInfo:

	string list    = WaveList("*", ",", "")
	string sortKey = ""
	string cmd

	list = list[0, strlen(list) - 2] //remove the trailing comma or "invalid column name" error

	// set the sortKey string
	strswitch(ctrlName)

		case "SortFilenamesButton":
			//			Sort GFilenames, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GFilenames,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "Filenames"
			break

		case "SortLabelsButton":
			//			Sort GLabels, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GLabels,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "Labels"
			break

		case "SortDateAndTimeButton":
			//			Sort GDateTime, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GDateTime,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "DateAndTime"

			break

		case "SortIntentButton":
			//			Sort GIntent,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "Intent"

			break

		case "SortIDButton":
			//			Sort G_ID,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			NVAR gValidUUID = root:Packages:NIST:VSANS:Globals:gValidUUID
			if(gValidUUID)
				sortKey = "UUID"
			else
				sortKey = "Group_ID"
			endif
			break

		case "SortLambdaButton":
			//			Sort GLambda, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GLambda,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "Lambda"

			break

		case "SortCountTimButton":
			//			Sort GCntTime, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GCntTime,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "CntTime"

			break

		case "SortSDDFButton":
			//			Sort GTotCnts, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GTotCnts,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "SDD_F"

			break

		case "SortCountRateFButton":
			//			Sort GCntRate, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GCntRate,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "CntRate_F"

			break

		case "SortMonitorCountsButton":
			sortKey = "MCR"

			break

		case "SortTransmissionButton":
			//			Sort GTransmission, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GTransmission,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "Transmission"

			break

		case "SortPurposeButton":
			//			Sort GThickness, GSuffix, GFilenames, GLabels, GDateTime, GSDD, GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness, GXCenter, GYCenter, GNumAttens, GRunNumber, GIsTrans, GRot, GTemp, GField, GMCR
			//			Sort GPurpose,  GPurpose, GFilenames, GLabels, GDateTime,  GLambda, GCntTime, GTotCnts, GCntRate, GTransmission, GThickness,   GNumAttens,   GRot, GTemp, GField, GMCR, GIntent, G_ID
			sortKey = "Purpose"

			break

		default:
			// no default action
			break
	endswitch

//TODO UUID -- verify that the sort stil works correctly, even if UUID not displayed

	//do the sort
	//	sprintf cmd, "Sort %s, %s", sortKey,list
	// use braces and second key to keep anything with the same first "key" value in numerical run number order
	sprintf cmd, "Sort {%s,Filenames} %s", sortKey, list
	//	Print cmd			// For debugging

	Execute cmd

	// insert the "not-RAW-Files" again
	if(notRAWcount > 0)
		InsertPoints rawCount, notRAWcount, GFilenames
		GFilenames[rawCount, fileCount - 1] = notRAWlist[p - rawCount]
	endif

	SetDataFolder root:

End



//
//Macro V_VerifyImportantUnits(fname,detStr)
//	string fname,detStr
//
//	V_fVerifyImportantUnits(fname,detStr)
//EndMacro

Macro V_VerifyImportantUnits(fname)
	string fname

	V_fVerifyImportantUnits(fname)
EndMacro

//
// need to update all of these calls to take different carriages into account
// (many of the calls are missing detStr)
//
// add in proper calls to be sure resolution information is written correctly
//
// where is the new attenuator written (how do I deal with it?)
//
// what else is missing/incorrect in the files?
// -- add to the "Patch New Files 2026"
//
//
// the units listed here are the units I'm expecting for the calculations
//
//Function V_fVerifyImportantUnits(string fname, string detStr)
Function V_fVerifyImportantUnits(string fname)

	variable val, val2, nn,ii
	string str,detStr,tmpStr

	DoWindow/F HdrWin
	if(V_flag == 0)
		NewNotebook/F=1/N=HdrWin as "Header_Values"
	else
		Notebook HdrWin selection={startOfFile, endOfFile}
		Notebook HdrWin,textRGB=(0,0,0),text="\r"
	endif
		
	tmpStr = "FILE:  "+fname+"\r"
	Notebook HdrWin,font="Helvetica Neue"
	Notebook HdrWin,fsize=13,fstyle=1,textRGB=(0,0,0),text=tmpStr
	Notebook HdrWin,textRGB=(0,0,0),text="\r"

//	Notebook HdrWin,fstyle=1,text=sname
//	tmpStr = "\t\t"+date_time+"\r"
//	Notebook HdrWin,fstyle=0,text=tmpStr

	
	sprintf tmpStr, "*** units listed are the EXPECTED units ****\r"
	Notebook HdrWin,fstyle=1,textRGB=(0,0,0),text=tmpStr
	
	sprintf tmpStr,"*** verify that the value makes sense with the listed units ***\r"
	Notebook HdrWin,fstyle=1,textRGB=(0,0,0),text=tmpStr
//	Print "	Detector Panel FL"
	Notebook HdrWin,textRGB=(0,0,0),text="\r"
	
//// loop over all detectors
	nn = ItemsInList(ksDetectorListAll)
	for(ii = 0; ii < nn; ii += 1)
		detStr     = StringFromList(ii, ksDetectorListAll, ";")
		sprintf tmpStr, "DETECTOR  "+detStr+"\r"
		Notebook HdrWin,fstyle=1,textRGB=(0,0,0),text=tmpStr
		Notebook HdrWin,textRGB=(0,0,0),text="\r"

		if(cmpstr(detStr,"B") == 0)
			str = V_IdentifyBackDetectorType(fname, 1)
			sprintf tmpStr,"Detector description = %s\r", str
			Notebook HdrWin,fstyle=1,textRGB=(0,0,0),text=tmpStr
		endif
		
		// detector distance [cm]
		val = V_getDet_NominalDistance(fname,detStr)
		sprintf tmpStr,"Sample to detector distance = %g [cm]\r", val
		Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr	
			
		val = V_getDet_ActualDistance(fname, detStr)
		sprintf tmpStr,"Sample to detector distance (with setback) = %g [cm]\r", val
		Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
				
		// number of (x,y) pixels
		val  = V_getDet_pixel_num_x(fname,detStr)
		val2 = V_getDet_pixel_num_y(fname,detStr)
		sprintf tmpStr,"Number of pixels (x,y) = (%d,%d)\r", val, val2
		Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

		if(cmpstr(detStr,"B") == 0)	
		// beam center (x,y) in [pixels], always for B
//		val  = V_getDet_beam_center_x_pix(fname,detStr)
//		val2 = V_getDet_beam_center_y_pix(fname,detStr)
		val  = V_getDet_beam_center_x(fname,detStr)
		val2 = V_getDet_beam_center_y(fname,detStr)
		sprintf tmpStr,"Beam center in [pixels] (x,y) = (%g,%g)\r", val, val2
		Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
		else
			// beam center (x,y) in [cm]
			val  = V_getDet_beam_center_x(fname,detStr)
			val2 = V_getDet_beam_center_y(fname,detStr)
			sprintf tmpStr,"Beam center in [cm] (x,y) = (%g,%g)\r", val, val2
			Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
		endif
		
		// lateral offset in [cm]
		val = V_getDet_LateralOffset(fname,detStr)
		sprintf tmpStr,"Lateral offset = %g [cm]\r", val
		Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
			
		// pixel fwhm (x,y) in [cm]
		val  = V_getDet_pixel_fwhm_x(fname,detStr)
		val2 = V_getDet_pixel_fwhm_y(fname,detStr)
		sprintf tmpStr,"Pixel FWHM (x,y) = (%g,%g) [cm]\r", val, val2
		Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
			
		// tube width [mm]
		val = V_getDet_tubeWidth(fname,detStr)
		sprintf tmpStr,"Tube width = %g [mm]\r", val
		Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
			
		// pixel size (x,y) in [mm]
		val  = V_getDet_x_pixel_size(fname,detStr)
		val2 = V_getDet_y_pixel_size(fname,detStr)
		sprintf tmpStr,"Pixel size (x,y) = (%g,%g) [mm]\r", val, val2
		Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
			
		Notebook HdrWin,textRGB=(0,0,0),text="\r"

	endfor
///// end loop over all detectors

	tmpStr = "COLLIMATION:\r"
	Notebook HdrWin,fstyle=1,textRGB=(0,0,0),text=tmpStr
	
	// collimation type as identified
	str = V_IdentifyCollimation(fname)
	sprintf tmpStr,"Collimation type = %s\r", str
	Notebook HdrWin,fstyle=1,textRGB=(0,0,0),text=tmpStr

	// number of guides
	str = V_getNumberOfGuides(fname)
	sprintf tmpStr,"Number of Guides = %s\r", str
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
		
	// wavelength (A)
	val = V_getWavelength(fname)
	sprintf tmpStr,"Wavelength = %g [A]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
			
	// wavelength spread (dimensionless)
	val = V_getWavelength_spread(fname)
	sprintf tmpStr,"Wavelength spread = %g [-]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
	
//	// beam stop size, diameter in [mm]
	val = V_getBeamStopC2_size(fname)
	sprintf tmpStr,"Beam stop diameter C2 (middle) = %g [mm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	// beamstop 3 shape
	str = V_getBeamStopC3_shape(fname)
	sprintf tmpStr,"BeamStop C3 (back) shape = %s\r", str
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
	
	val = V_getBeamStopC3_size(fname)
	sprintf tmpStr,"Beam stop diameter C3 (back) = %g [mm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	val = V_getBeamStopC3_height(fname)
	sprintf tmpStr,"Beam stop height C3 (back) = %g [mm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
	
	val = V_getBeamStopC3_width(fname)
	sprintf tmpStr,"Beam stop width C3 (back) = %g [mm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	Notebook HdrWin,textRGB=(0,0,0),text="\r"
		
	// sample aperture diameter [mm]
	// Call V_getSampleAp2_size since V_getSampleAp_size is the "internal" sample aperture, (not ever used?)
	str = V_getSampleAp2_shape(fname)
	sprintf tmpStr,"Sample aperture shape = %s\r", str
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
	
	val = V_getSampleAp2_size(fname)
	sprintf tmpStr,"Sample aperture diameter = %g [cm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	val = V_getSampleAp2_height(fname)
	sprintf tmpStr,"Sample aperture height = %g [cm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	val = V_getSampleAp2_width(fname)
	sprintf tmpStr,"Sample aperture width = %g [cm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
	
	// sample aperture distance (to sample, only a few cm) = [cm]
	val = V_getSampleAp2_distance(fname)
	sprintf tmpStr,"Sample aperture distance to sample = %g [cm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr


	Notebook HdrWin,textRGB=(0,0,0),text="\r"

	// source aperture shape
	str = V_getSourceAp_shape(fname)
	sprintf tmpStr,"Source aperture shape = %s\r", str
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	// source aperture diameter [mm] (derived a text value!)
	str = V_getSourceAp_size(fname)
	sprintf tmpStr,"Source aperture diameter = %s [mm]\r", str
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	// if rectangular, height and width will be reported
	val   = V_getSourceAp_height(fname) 
	sprintf tmpStr,"Source aperture height = %g [mm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr
	
	val    = V_getSourceAp_width(fname) 
	sprintf tmpStr,"Source aperture width = %g [mm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	// source aperture distance [cm]
	val = V_getSourceAp_distance(fname)
	sprintf tmpStr,"Source aperture to sample distance = %g [cm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	Notebook HdrWin,textRGB=(0,0,0),text="\r\r"


	tmpStr = "SAMPLE:\r"
	Notebook HdrWin,fstyle=1,textRGB=(0,0,0),text=tmpStr

	// sample label
	str = V_getSampleDescription(fname)
	sprintf tmpStr,"Sample description = %s\r", str
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr

	// sample thickness [cm]
	val = V_getSampleThickness(fname)
	sprintf tmpStr,"Sample thickness = %g [cm]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr	

	// sample transmission
	val = V_getSampleTransmission(fname)
	sprintf tmpStr,"Sample transmission = %g [-]\r", val
	Notebook HdrWin,fstyle=0,textRGB=(0,0,0),text=tmpStr	
		
//return to the top of the notebook
//	Notebook HdrWin selection={startOfFile,startOfFile}
	
	return (0)
End





