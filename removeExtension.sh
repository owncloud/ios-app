#! /bin/bash

# Copyright (C) 2023-2026, ownCloud GmbH.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
 
 VERSION="1.0.0"
 
 #Define output formats
 BOLD="$(tput bold)"
 WARN="$(tput setaf 1)"
 SUCCESS="$(tput setaf 2)"
 INFO="$(tput setaf 3)"
 NC="$(tput sgr0)" # No Color
 
 usage()
 {
   echo "Usage:  $0 \"Path to IPA\" \"Target Name\""
   echo "Version: ${VERSION}"
   echo ""
   exit 1
 }

 
 #Check if all required parameters exist
 if [ $# -lt 2 ]; then
   usage
 fi
 
 echo
 echo "${BOLD}${SUCCESS}Remove Extension Tool${NC}"
 echo "Version ${VERSION}"
 echo
 
 # Extract the file name from the path
IPA_FILE=$1
 APPTEMP="apptemp"
 APPPATH="$APPTEMP/ownCloud.app"

 
 # Delete previous temporal app folder if exist
 if [ -d  "$APPTEMP" ]; then
	 rm -rf "$APPTEMP"
 fi
 
 # Create temp directory
 mkdir $APPTEMP
 
 export PATH=$PATH:/usr/libexec
 
 # Unzip ipa
 echo "${SUCCESS}Unzipping ipa…${NC}"
 echo ""
 
 unzip -q "$IPA_FILE" -d "$APPTEMP" || { echo "${WARN}Failed to unzip ipa file${NC}"; exit 1; }
 
 if [ ! -d "$APPPATH" ]; then
	APPPATH="$APPTEMP/Payload/ownCloud.app"
 fi
 
EXTENSIONPATH="$APPPATH/PlugIns/$2.appex"
 
echo "${SUCCESS}Remove $EXTENSIONPATH ${NC}"

# Remove the extension
rm -rf "$EXTENSIONPATH"

# Delete input IPA file
rm -rf "$IPA_FILE"
 
# Generate new Payload
echo ""
echo "${SUCCESS}Packing new ipa…${NC}"
pushd "$APPTEMP"
zip -q -r "../$IPA_FILE" *
popd
 
# Delete previous temporal app folder if exist
if [ -d  "$APPTEMP" ]; then
	rm -rf "$APPTEMP"
fi
