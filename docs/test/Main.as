/**
 *	@author  >> Justin Windle
 *	@link	 >> soulwire.co.uk
 * 
 * 
 */

import com.soulwire.media.MotionTracker;
import com.soulwire.geom.ColourMatrix;
import flash.display.BitmapData;
import flash.filters.ColorMatrixFilter;
import mx.controls.NumericStepper;
 
class Main extends MovieClip
{

	/*
	========================================================
	| Private Variables                         | Data Type  
	========================================================
	*/

	private var _motionTracker:					MotionTracker;

	private var _vid:							MovieClip;
	private var _target:						MovieClip;
	private var _bounds:						MovieClip;
	private var _output:						MovieClip;
	private var _source:						MovieClip;
	private var _video:							BitmapData;
	private var _matrix:						ColourMatrix;
	
	private var blurStep:						NumericStepper;
	private var brightnessStep:					NumericStepper;
	private var contrastStep:					NumericStepper;
	private var areaStep:						NumericStepper;
	private var scope:							Object;

	private var cam:							Camera;
	/*
	========================================================
	| Constructor
	========================================================
	*/

	public function Main ()
	{
		/*** SETUP ***/
		var camW:Number = 300;
		var camH:Number = 200;

		// Create the camera
		var cam = Camera.get();
		this.
		cam.setMode (camW, camH, 60, false);
		_root.velo.text=(cam.fps);


		// Attach the camera to the video
		_vid.video._width = camW;
		_vid.video._height = camH;
		_vid.video.attachVideo ( cam );

		// Create the Motion Tracker
		_motionTracker = new MotionTracker( _vid );

		// We flip the input as we want a mirror image
		_motionTracker.flipInput = true;

		/*** Create a few things to help us visualise what the MotionTracker is doing... ***/
		_matrix = new ColourMatrix();
		_matrix.brightness = _motionTracker.brightness;
		_matrix.contrast = _motionTracker.contrast;

		// Display the camera input with the same filters (minus the blur) as the MotionTracker is using
		_video = new BitmapData( camW, camH, false, 0 );
		_source = createEmptyMovieClip( '_source', getNextHighestDepth() );
		_source.attachBitmap( _video, 0, 'auto', true );
		_source._xscale = -100;
		_source._x = camW;
		_source.filters = [ new ColorMatrixFilter( _matrix.getMatrix() ) ];

		// Show the image the MotionTracker is processing and using to track
		_output = createEmptyMovieClip( '_output', getNextHighestDepth() );
		_output.attachBitmap( _motionTracker.trackingImage, 0, 'auto', true );
		_output._x = camW;

		// A MovieClip to represent the tracking poNumber
		_target = createEmptyMovieClip( '_target', getNextHighestDepth() );
		_target.lineStyle ( 0, 0xFFFFFF );
		_target.drawCircle ( 0, 0, 10 );
		drawCircle( _target, 10 )

		// A box to represent the activity area
		_bounds = createEmptyMovieClip( '_bounds', getNextHighestDepth() );
		_bounds._x = _output._x;
		_bounds._y = _output._y;

		// Configure the UI
		var listener:Object = new Object();
		listener.scope = this;
		listener.change = setValues;
		blurStep.addEventListener("change", listener);
		brightnessStep.addEventListener("change", listener);
		contrastStep.addEventListener("change", listener);
		areaStep.addEventListener("change", listener);

		// Get going!
		onEnterFrame = track;
	}
	
	private function drawCircle( target:MovieClip, radius:Number ):Void
	{
		/*
		var x:Number = radius;
		var y:Number = radius;
		with (target)
		{
			moveTo(x + radius, y);
			curveTo(radius + x, Math.tan(Math.PI / 8) * radius + y, Math.sin(Math.PI / 4) * radius + x, Math.sin(Math.PI / 4) * radius + y);
			curveTo(Math.tan(Math.PI / 8) * radius + x, radius + y, x, radius + y);
			curveTo(-Math.tan(Math.PI / 8) * radius + x, radius+ y, -Math.sin(Math.PI / 4) * radius + x, Math.sin(Math.PI / 4) * radius + y);
			curveTo(-radius + x, Math.tan(Math.PI / 8) * radius + y, -radius + x, y);
			curveTo(-radius + x, -Math.tan(Math.PI / 8) * radius + y, -Math.sin(Math.PI / 4) * radius + x, -Math.sin(Math.PI / 4) * radius + y);
			curveTo(-Math.tan(Math.PI / 8) * radius + x, -radius + y, x, -radius + y);
			curveTo(Math.tan(Math.PI / 8) * radius + x, -radius + y, Math.sin(Math.PI / 4) * radius + x, -Math.sin(Math.PI / 4) * radius + y);
			curveTo(radius + x, -Math.tan(Math.PI / 8) * radius + y, radius + x, y);
		}
		//*/
	}

	private function drawRect( target:MovieClip, x:Number, y:Number, w:Number, h:Number ):Void
	{
		target.moveTo( x, y );
		target.lineTo( x + w, y );
		target.lineTo( x + w, y + h );
		target.lineTo( x, y + h );
		target.lineTo( x, y );
	}
	
	/*
	========================================================
	| Event Handlers
	========================================================
	*/

	private function track ():Void
	{
		// Tell the MotionTracker to update itself
		_motionTracker.track ();

		// Move the target with some easing
		//_target._x += ((_motionTracker.x + _bounds._x) - _target._x) / 10;
		//_target._y += ((_motionTracker.y + _bounds._y) - _target._y) / 10;

		_video.draw ( _motionTracker.input );
		//trace(_motionTracker.motionArea.x)

		// If there is enough movement (see the MotionTracker's minArea property) then continue
		//if ( !_motionTracker.hasMovement ) return;

		// Draw the motion bounds so we can see what the MotionTracker is doing
		//_bounds.clear ();
		//_bounds.lineStyle ( 0, 0xFFFFFF );
		//drawRect( _bounds, _motionTracker.motionArea.x, _motionTracker.motionArea.y, _motionTracker.motionArea.width, _motionTracker.motionArea.height );
	}
	
	private function setValues ( e:Object ):Void
	{
		switch ( e.target._name )
		{
			case 'blurStep' :
				scope._motionTracker.blur = scope.blurStep.value;
				break;

			case 'brightnessStep' :
				scope._motionTracker.brightness = scope._matrix.brightness = scope.brightnessStep.value;
				break;

			case 'contrastStep' :
				scope._motionTracker.contrast = scope._matrix.contrast = scope.contrastStep.value;
				break;

			case 'areaStep' :
				scope._motionTracker.minArea = scope.areaStep.value;
				break;
		}
		scope._source.filters = [ new ColorMatrixFilter( scope._matrix.getMatrix() ) ];
	}
	
}
