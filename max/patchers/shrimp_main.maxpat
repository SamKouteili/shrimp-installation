{
	"patcher" : 	{
		"fileversion" : 1,
		"appversion" : 		{
			"major" : 8,
			"minor" : 6,
			"revision" : 0,
			"architecture" : "x64",
			"modernui" : 1
		},
		"classnamespace" : "box",
		"rect" : [ 50.0, 50.0, 1200.0, 850.0 ],
		"bglocked" : 0,
		"openinpresentation" : 1,
		"default_fontsize" : 12.0,
		"default_fontface" : 0,
		"default_fontname" : "Arial",
		"gridonopen" : 1,
		"gridsize" : [ 15.0, 15.0 ],
		"gridsnaponopen" : 1,
		"objectsnaponopen" : 1,
		"statusbarvisible" : 2,
		"toolbarvisible" : 1,
		"lefttoolbarpinned" : 0,
		"toptoolbarpinned" : 0,
		"righttoolbarpinned" : 0,
		"bottomtoolbarpinned" : 0,
		"toolbars_unpinned_last_save" : 0,
		"tallnewobj" : 0,
		"boxanimatetime" : 200,
		"enablehscroll" : 1,
		"enablevscroll" : 1,
		"devicewidth" : 0.0,
		"description" : "Shrimp Main — 2-camera compositor with projector output",
		"digest" : "",
		"tags" : "",
		"style" : "",
		"subpatcher_template" : "",
		"assistshowspatchername" : 0,
		"boxes" : [
			{
				"box" : 				{
					"id" : "title",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 30.0, 15.0, 300.0, 24.0 ],
					"text" : "SHRIMP — Eyeball Camera Compositor",
					"fontsize" : 16.0,
					"fontface" : 1,
					"presentation" : 1,
					"presentation_rect" : [ 15.0, 10.0, 350.0, 24.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "comment_section_ctrl",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 30.0, 45.0, 200.0, 20.0 ],
					"text" : "── Master Controls ──",
					"fontface" : 1
				}
			},
			{
				"box" : 				{
					"id" : "start_toggle",
					"maxclass" : "toggle",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "int" ],
					"parameter_enable" : 0,
					"patching_rect" : [ 30.0, 75.0, 30.0, 30.0 ],
					"presentation" : 1,
					"presentation_rect" : [ 15.0, 45.0, 30.0, 30.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "comment_startstop",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 65.0, 80.0, 80.0, 20.0 ],
					"text" : "Start / Stop",
					"presentation" : 1,
					"presentation_rect" : [ 50.0, 52.0, 80.0, 20.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "render_metro",
					"maxclass" : "newobj",
					"numinlets" : 2,
					"numoutlets" : 1,
					"outlettype" : [ "bang" ],
					"patching_rect" : [ 30.0, 115.0, 72.0, 22.0 ],
					"text" : "metro 33"
				}
			},
			{
				"box" : 				{
					"id" : "comment_section_test",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 700.0, 45.0, 200.0, 20.0 ],
					"text" : "── Test Sources ──",
					"fontface" : 1
				}
			},
			{
				"box" : 				{
					"id" : "comment_test_info",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 700.0, 65.0, 350.0, 34.0 ],
					"text" : "Enable these to test compositing without cameras.\nDisconnect cam_input outlets and connect noise/movie instead.",
					"linecount" : 2
				}
			},
			{
				"box" : 				{
					"id" : "test_noise1",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 700.0, 110.0, 210.0, 22.0 ],
					"text" : "jit.noise 4 char 640 480"
				}
			},
			{
				"box" : 				{
					"id" : "test_noise2",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 700.0, 145.0, 210.0, 22.0 ],
					"text" : "jit.noise 4 char 640 480"
				}
			},
			{
				"box" : 				{
					"id" : "comment_section_cam",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 30.0, 150.0, 200.0, 20.0 ],
					"text" : "── Camera Inputs ──",
					"fontface" : 1
				}
			},
			{
				"box" : 				{
					"id" : "comment_eye_l",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 30.0, 170.0, 120.0, 20.0 ],
					"text" : "Eye Left (port 7401)",
					"presentation" : 1,
					"presentation_rect" : [ 15.0, 90.0, 150.0, 20.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "cam_input_1",
					"maxclass" : "bpatcher",
					"name" : "cam_input.maxpat",
					"numinlets" : 0,
					"numoutlets" : 1,
					"outlettype" : [ "jit_matrix" ],
					"patching_rect" : [ 30.0, 195.0, 230.0, 250.0 ],
					"args" : [ 7401 ],
					"presentation" : 1,
					"presentation_rect" : [ 15.0, 110.0, 230.0, 250.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "comment_eye_r",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 300.0, 170.0, 130.0, 20.0 ],
					"text" : "Eye Right (port 7402)",
					"presentation" : 1,
					"presentation_rect" : [ 260.0, 90.0, 150.0, 20.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "cam_input_2",
					"maxclass" : "bpatcher",
					"name" : "cam_input.maxpat",
					"numinlets" : 0,
					"numoutlets" : 1,
					"outlettype" : [ "jit_matrix" ],
					"patching_rect" : [ 300.0, 195.0, 230.0, 250.0 ],
					"args" : [ 7402 ],
					"presentation" : 1,
					"presentation_rect" : [ 260.0, 110.0, 230.0, 250.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "comment_section_comp",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 30.0, 465.0, 200.0, 20.0 ],
					"text" : "── Compositor ──",
					"fontface" : 1
				}
			},
			{
				"box" : 				{
					"id" : "compositor",
					"maxclass" : "bpatcher",
					"name" : "compositor.maxpat",
					"numinlets" : 2,
					"numoutlets" : 1,
					"outlettype" : [ "jit_matrix" ],
					"patching_rect" : [ 30.0, 490.0, 500.0, 160.0 ],
					"presentation" : 1,
					"presentation_rect" : [ 15.0, 375.0, 500.0, 160.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "comment_section_output",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 600.0, 465.0, 200.0, 20.0 ],
					"text" : "── Output ──",
					"fontface" : 1
				}
			},
			{
				"box" : 				{
					"id" : "gl_texture",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_gl_texture", "" ],
					"patching_rect" : [ 600.0, 530.0, 180.0, 22.0 ],
					"text" : "jit.gl.texture shrimp"
				}
			},
			{
				"box" : 				{
					"id" : "gl_videoplane",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 600.0, 560.0, 280.0, 22.0 ],
					"text" : "jit.gl.videoplane shrimp @transform_reset 2"
				}
			},
			{
				"box" : 				{
					"id" : "gl_render",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "bang", "" ],
					"patching_rect" : [ 600.0, 600.0, 300.0, 22.0 ],
					"text" : "jit.gl.render shrimp @erase_color 0. 0. 0. 1."
				}
			},
			{
				"box" : 				{
					"id" : "jit_world",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 600.0, 640.0, 350.0, 22.0 ],
					"text" : "jit.world shrimp @size 1920 1080 @fullscreen 0 @floating 1"
				}
			},
			{
				"box" : 				{
					"id" : "fullscreen_toggle",
					"maxclass" : "toggle",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "int" ],
					"parameter_enable" : 0,
					"patching_rect" : [ 600.0, 490.0, 24.0, 24.0 ],
					"presentation" : 1,
					"presentation_rect" : [ 530.0, 375.0, 24.0, 24.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "comment_fullscreen",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 630.0, 493.0, 80.0, 20.0 ],
					"text" : "fullscreen",
					"presentation" : 1,
					"presentation_rect" : [ 558.0, 378.0, 80.0, 20.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "fullscreen_prepend",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 600.0, 670.0, 120.0, 22.0 ],
					"text" : "prepend fullscreen"
				}
			},
			{
				"box" : 				{
					"id" : "comment_section_bridge",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 600.0, 195.0, 200.0, 20.0 ],
					"text" : "── Python Bridge ──",
					"fontface" : 1
				}
			},
			{
				"box" : 				{
					"id" : "comment_bridge_info",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 600.0, 215.0, 400.0, 48.0 ],
					"text" : "Start/stop the Python camera bridge.\nEdit the IPs below to match your ESP32-CAMs.\nUse --test flag to run without cameras.",
					"linecount" : 3
				}
			},
			{
				"box" : 				{
					"id" : "bridge_start",
					"maxclass" : "message",
					"numinlets" : 2,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 600.0, 275.0, 450.0, 22.0 ],
					"text" : "python3 code/cam_bridge.py --cam1 http://192.168.1.100:81/stream --cam2 http://192.168.1.101:81/stream",
					"presentation" : 1,
					"presentation_rect" : [ 530.0, 110.0, 450.0, 22.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "bridge_test",
					"maxclass" : "message",
					"numinlets" : 2,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 600.0, 305.0, 260.0, 22.0 ],
					"text" : "python3 code/cam_bridge.py --test",
					"presentation" : 1,
					"presentation_rect" : [ 530.0, 140.0, 260.0, 22.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "bridge_stop",
					"maxclass" : "message",
					"numinlets" : 2,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 600.0, 335.0, 50.0, 22.0 ],
					"text" : "kill",
					"presentation" : 1,
					"presentation_rect" : [ 530.0, 170.0, 50.0, 22.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "shell",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 5,
					"outlettype" : [ "", "", "", "int", "int" ],
					"patching_rect" : [ 600.0, 370.0, 100.0, 22.0 ],
					"text" : "shell"
				}
			},
			{
				"box" : 				{
					"id" : "shell_output",
					"maxclass" : "message",
					"numinlets" : 2,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 600.0, 400.0, 350.0, 22.0 ],
					"text" : "(bridge output appears here)",
					"presentation" : 1,
					"presentation_rect" : [ 530.0, 200.0, 350.0, 22.0 ]
				}
			}
		],
		"lines" : [
			{
				"patchline" : 				{
					"source" : [ "start_toggle", 0 ],
					"destination" : [ "render_metro", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "cam_input_1", 0 ],
					"destination" : [ "compositor", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "cam_input_2", 0 ],
					"destination" : [ "compositor", 1 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "compositor", 0 ],
					"destination" : [ "gl_texture", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "gl_texture", 0 ],
					"destination" : [ "gl_videoplane", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "render_metro", 0 ],
					"destination" : [ "gl_render", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "fullscreen_toggle", 0 ],
					"destination" : [ "fullscreen_prepend", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "fullscreen_prepend", 0 ],
					"destination" : [ "jit_world", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "bridge_start", 0 ],
					"destination" : [ "shell", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "bridge_test", 0 ],
					"destination" : [ "shell", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "bridge_stop", 0 ],
					"destination" : [ "shell", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "shell", 0 ],
					"destination" : [ "shell_output", 1 ]
				}
			}
		]
	}
}
