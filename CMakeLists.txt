cmake_minimum_required(VERSION 3.12)

if(APPLE AND NOT CMAKE_OSX_SYSROOT)
    execute_process(
        COMMAND xcrun --sdk macosx --show-sdk-path
        OUTPUT_VARIABLE _sdk_path
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
    set(CMAKE_OSX_SYSROOT "${_sdk_path}" CACHE PATH "macOS SDK" FORCE)
endif()


project(Httpack VERSION 0.1.1 LANGUAGES C OBJC)

set(HTTRACK_WANT_VERBOSE 0)

set(HTTRACK_SOURCES 
	htscore.c htsparse.c htsback.c htscache.c 
	htscatchurl.c htsfilters.c htsftp.c htshash.c coucal/coucal.c
	htshelp.c htslib.c htscoremain.c htscache.c
	htsname.c htsrobots.c htstools.c htswizard.c 
	htsalias.c htsthread.c htsindex.c htsbauth.c 
	htsmd5.c htszlib.c htswrap.c htsconcat.c 
	htsmodules.c htscharset.c punycode.c htsencoding.c
    htspure.c
	md5.c
	minizip/ioapi.c minizip/mztools.c minizip/unzip.c minizip/zip.c
)

set(HTTRACK_HEADERS
	hts-indextmpl.h htsalias.h htsback.h htsbase.h htssafe.h
	htsbasenet.h htsbauth.h htscache.h htscatchurl.h
	htsconfig.h htscore.h htsparse.h htscoremain.h htsdefines.h
	htsfilters.h htsftp.h htsglobal.h htshash.h coucal/coucal.h
	htshelp.h htsindex.h htslib.h htsmd5.h
	htsmodules.h htsname.h htsnet.h
	htsopt.h htsrobots.h htsthread.h
	htstools.h htswizard.h htswrap.h htszlib.h
	htsstrings.h htsarrays.h httrack-library.h
	htscharset.h punycode.h htsencoding.h
	htsentities.h htsentities.sh htsbasiccharsets.sh htscodepages.h 
	htspure.h
	md5.h coucal/murmurhash3.h 
	minizip/crypt.h minizip/ioapi.h minizip/mztools.h minizip/unzip.h minizip/zip.h
)

set(HTTRACK_SRC_ROOT ${CMAKE_CURRENT_SOURCE_DIR}/httrack/src)

list(TRANSFORM HTTRACK_SOURCES PREPEND "${HTTRACK_SRC_ROOT}/")
list(TRANSFORM HTTRACK_HEADERS PREPEND "${HTTRACK_SRC_ROOT}/")

add_library(httr_lib STATIC ${HTTRACK_SOURCES})
target_sources(httr_lib PRIVATE ${HTTRACK_HEADERS})
set_property(TARGET httr_lib PROPERTY C_STANDARD 90)

target_include_directories(httr_lib PUBLIC 
	"${HTTRACK_SRC_ROOT}/coucal"
	"${HTTRACK_SRC_ROOT}"
)


set(LIBRESSL_ROOT_DIR "${CMAKE_CURRENT_SOURCE_DIR}/httrack/portable")

# TODO: ne fonctionne qu'avec les projets neufs, pas avec ceux deja existants
if(NOT EXISTS "${LIBRESSL_ROOT_DIR}/ssl/VERSION")
  execute_process(
	COMMAND "./autogen.sh" WORKING_DIRECTORY "${LIBRESSL_ROOT_DIR}"
  )
endif()

set(LIBRESSL_TESTS OFF CACHE BOOL "Build LibreSSL tests" FORCE)
add_subdirectory("${LIBRESSL_ROOT_DIR}" "${CMAKE_CURRENT_BINARY_DIR}/libssl")

# list(APPEND CMAKE_MODULE_PATH "${LIBRESSL_ROOT_DIR}")
# find_package(LibreSSL REQUIRED)

target_link_libraries(httr_lib PUBLIC 
	# LibreSSL::Crypto 
	# LibreSSL::SSL # doesnt provide SSL_library_init & alii for some reason
	# LibreSSL::TLS
	crypto ssl tls
)

find_package(ZLIB REQUIRED)
find_package(Iconv REQUIRED)  # macOS only, but safe

target_link_libraries(httr_lib PUBLIC 
	ZLIB::ZLIB 
	Iconv::Iconv 
)

target_compile_definitions(httr_lib PUBLIC
    # HTTRACK_SKIP_GNU_BUILDTOOLS=1
    HTS_DO_NOT_REDEFINE_in_addr_t=1
    HAVE_STRNLEN=1
)
target_compile_options(httr_lib PUBLIC
    -Wint-conversion
    -Wshadow
)

if(HTTRACK_WANT_VERBOSE)
    target_compile_definitions(httr_lib PUBLIC
			#HTTRACK_SKIP_GNU_BUILDTOOLS=1
			DEBUG_ROBOTS=1
			DEBUG=3
			HDEBUG=2
			BDEBUG=1
			HTS_DEBUG_CLOSESOCK=1
			DEBUGCA=1
			FTP_DEBUG=1
    )
endif()

add_executable(httr
	"${HTTRACK_SRC_ROOT}/httrack.c"
	"${HTTRACK_SRC_ROOT}/httrack.h"
)
target_link_libraries(httr PRIVATE httr_lib)

if(APPLE)
    ### set the lowest xcode 26 handles
    set(MAX_SDK "10.8")
    set(CMAKE_OSX_DEPLOYMENT_TARGET ${MAX_SDK})
    #set(MACOSX_DEPLOYMENT_TARGET ${MAX_SDK})

	set(MACOSX_BUNDLE_GUI_IDENTIFIER "com.github.meithal.httpack")

    set(HTTPACK_SOURCES
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/AppDelegate.h
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/AppDelegate.m
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/main.m
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/Base.lproj/MainMenu.xib
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/ControllerMainMenu.h
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/ControllerMainMenu.m
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/ModelsApp.h
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/ModelsApp.m
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/CoreLogic.h
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/CoreLogic.m
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/AppProvidedServices.m
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/AppProvidedServices.h
        ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/retro_comp.h
    )
	add_executable(
		Httpack
		MACOSX_BUNDLE
        "${HTTPACK_SOURCES}"
	)
 
	target_sources(Httpack PRIVATE
        "${CMAKE_CURRENT_LIST_DIR}/TODO.md"
        "${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/plist.in"
    )
	target_sources(Httpack PRIVATE
        "${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/TexturedFullScreen.png"
    )

	target_link_libraries(
        Httpack PRIVATE httr_lib
        "-framework AppKit -framework WebKit -framework Metal -framework QuickLookThumbnailing"
    )
	target_include_directories(Httpack PRIVATE "${HTTRACK_SRC_ROOT}")
    target_compile_definitions(Httpack PRIVATE HTS_INTERNAL_BYTECODE HTTRACK_WANT_VERBOSE=${HTTRACK_WANT_VERBOSE})
    
	set_source_files_properties(
		${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/Base.lproj/MainMenu.xib
		  PROPERTIES
		    MACOSX_PACKAGE_LOCATION Resources
	)
	set_source_files_properties(
		${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/TexturedFullScreen.png
		  PROPERTIES
		    MACOSX_PACKAGE_LOCATION Resources
	)

	set_target_properties(
		Httpack
		  PROPERTIES
		    MACOSX_BUNDLE 1
		    MACOSX_BUNDLE_GUI_IDENTIFIER ${MACOSX_BUNDLE_GUI_IDENTIFIER}
            XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER ${MACOSX_BUNDLE_GUI_IDENTIFIER}
		    MACOSX_BUNDLE_INFO_PLIST ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/plist.in
	)
 
    ######### RETROCOMPATIBILITY ########
    if(RETRO_CHECK) # permet d'eprouver la retrocompatibilité, mais entre en conflit avec headers systeme
        target_compile_options(Httpack PRIVATE
            -fobjc-abi-version=1  # sur gcc on peut meme mettre 0 pour desactiver Objective C 2
        )

        add_executable(
            Httpack_retrocompatibility
            "${HTTPACK_SOURCES}"
            ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/stubs_gcc.h
            ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/stubs_gcc.h
            ${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/retro_test.sh
        )
        set_target_properties(Httpack_retrocompatibility PROPERTIES LINKER_LANGUAGE C)
        
        add_custom_command(TARGET Httpack_retrocompatibility PRE_BUILD
            COMMAND bash -c '/opt/homebrew/bin/gcc-16 -objc-verion=objc1 -include stubs_gcc.h -DRETRO_CHECK=1  -DHTS_DO_NOT_REDEFINE_in_addr_t=1 -DHAVE_STRNLEN=1 -I. -I./httrack/src -I./httrack/src/coucal -I./httrack/portable/include *.m'
            WORKING_DIRECTORY "${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/"
        )
        target_compile_definitions(Httpack_retrocompatibility PRIVATE RETROCHECK=1  HTS_DO_NOT_REDEFINE_in_addr_t=1 HAVE_STRNLEN=1)
        #target_compile_options(Httpack_retrocompatibility PRIVATE "-include stubs_gcc.h")
        target_precompile_headers(Httpack_retrocompatibility PUBLIC
            "${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMac/stubs_gcc.h"
        )
    endif()
    
    
	######### TESTING ###########
	enable_testing()
	# cf https://stackoverflow.com/a/78355693/13577241
	find_package(XCTest REQUIRED)

	xctest_add_bundle(UnitTests Httpack
    	${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMacTests/HttrackMacTests.m
    	${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMacTests/HttrackTests.m
        ${CMAKE_CURRENT_LIST_DIR}/httrack/src/htspure.c
        ${CMAKE_CURRENT_LIST_DIR}/httrack/src/htscharset.c
		${CMAKE_CURRENT_LIST_DIR}/httrack/src/punycode.c
	)
	target_include_directories(UnitTests PRIVATE 
		${CMAKE_CURRENT_LIST_DIR}/httrack/src
	)
	target_compile_definitions(
		UnitTests PRIVATE 
		HTS_TESTING_PURE
        HTS_TESTING_CHARSETS
		NDEBUG=1  # assert is useful but we want to check in runtime
	)
    target_link_libraries(UnitTests PRIVATE iconv)

	set_target_properties(UnitTests 
		PROPERTIES 
#		XCODE_ATTRIBUTE_TEST_HOST ""
#		XCODE_ATTRIBUTE_TEST_TARGET_NAME Httpack
		XCODE_PRODUCT_TYPE com.apple.product-type.bundle.unit-test
	)
	
	xctest_add_bundle(UITests Httpack
		${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMacUITests/HttrackMacUITests.m
		${CMAKE_CURRENT_LIST_DIR}/MacOS_GUI/HttrackMacUITests/HttrackMacUITestsLaunchTests.m
	)
	set_target_properties(
		UITests 
		 PROPERTIES 
#	      XCODE_ATTRIBUTE_TEST_HOST ""
#		  XCODE_ATTRIBUTE_BUNDLE_LOADER ""
#		  XCODE_ATTRIBUTE_TEST_TARGET_NAME Httpack
		  XCODE_PRODUCT_TYPE com.apple.product-type.bundle.ui-testing
	)

	########## DRAG&DROP INSTALLER ############
    # generate a DragNDrop installer
    set(CPACK_BUNDLE_NAME ${CMAKE_PROJECT_NAME})
    set(CPACK_GENERATOR "DragNDrop")
    install(TARGETS Httpack 
		BUNDLE
		COMPONENT Application
		DESTINATION .
	)
	set(CPACK_INSTALL_CMAKE_PROJECTS 
	   "${CMAKE_BINARY_DIR};${CMAKE_PROJECT_NAME};Application;/"
	)
    include(CPack)

endif()

