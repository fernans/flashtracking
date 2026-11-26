/**
 *	@author  >> Justin Windle
 *	@link	 >> soulwire.co.uk
 *	@version >> V1
 */

import com.soulwire.geom.ColourMatrix;
import flash.display.BitmapData;
import flash.display.BlendMode;
import flash.filters.BlurFilter;
import flash.filters.ColorMatrixFilter;
import flash.geom.Matrix;
import flash.geom.Point;
import flash.geom.Rectangle;

class com.soulwire.media.MotionTracker extends Point
{
	
	/*
	========================================================
	| Private Variables                         | Data Type  
	========================================================
	*/
	

	private static var DEFAULT_BLUR:			Number = 0;
	private static var DEFAULT_BRIGHTNESS:		Number = -100;
	private static var DEFAULT_CONTRAST:		Number = 100;
	private static var DEFAULT_AREA:			Number = 5;
	
	private var _src:							MovieClip;
	private var _now:							BitmapData;
	private var _old:							BitmapData;
	
	private var _blr:							BlurFilter;
	private var _cmx:							ColourMatrix;
	private var _col:							ColorMatrixFilter;
	private var _box:							Rectangle;
	private var _act:							Boolean;
	private var _mtx:							Matrix;
	private var _min:							Number;
	
	private var _cmxf:							ColourMatrix;
	private var _colf:							ColorMatrixFilter;
	
	/*
	========================================================
	| Constructor
	========================================================
	*/
	
	/**
	 * The MotionTracker class will track the movement within video data
	 * 
	 * @param	source	A video object which will be used to track motion
	 */
	
	public function MotionTracker( source:MovieClip ) 
	{
		super();
		
		input = source;
		trace(input._width)
		_cmx = new ColourMatrix();
		_blr = new BlurFilter();
		
		blur = DEFAULT_BLUR;
		minArea = DEFAULT_AREA;
		contrast = DEFAULT_CONTRAST;
		brightness = DEFAULT_BRIGHTNESS;
		
	}
	
	/*
	========================================================
	| Public Methods
	========================================================
	*/
	
	/**
	 * Track movement within the source Video object.
	 */
	
	public function track():Void
	{
		
/*
 flash.display.BlendMode.LIGHTEN
 flash.display.BlendMode.ADD
 flash.display.BlendMode.OVERLAY
 flash.display.BlendMode.DIFFERENCE
 flash.display.BlendMode.HARDLIGHT
 flash.display.BlendMode.SCREEN
flash.display.BlendMode.LAYER

 flash.display.BlendMode.SUBTRACT
 flash.display.BlendMode.ALPHA
 flash.display.BlendMode.DARKEN
 flash.display.BlendMode.ERASE
 flash.display.BlendMode.INVERT
 
 flash.display.BlendMode.MULTIPLY
 flash.display.BlendMode.NORMAL
 //*/
 		
 		 _old.draw( _src, _mtx);//, new Matrix(),null, 'lighten');

		 _old.applyFilter( _old, _old.rectangle, new Point(), _col );
		 _old.applyFilter( _old, _old.rectangle, new Point(), _blr );

		 _cmxf = new ColourMatrix();
		 _cmxf.brightness = -(_min/10);
 		 _colf = new ColorMatrixFilter( _cmxf.getMatrix() );
		 _now.applyFilter( _now, _now.rectangle, new Point(), _colf);
		 
		 _now.draw( _old, new Matrix(),null, 'lighten');
		 //_now.draw( _old, _mtx );
		 
		//_now.draw( _old, new Matrix(), null, 'lighten' );
		//_old.draw( _now, _mtx );
		
		//_now.applyFilter( _now, _now.rectangle, new Point(), _col );
		//_now.applyFilter( _now, _now.rectangle, new Point(), _blr );
		
		//_now.threshold( _now, _now.rectangle, new Point(), '>', 0xFF333333, 0xFFFFFFFF );

		
		var area:Rectangle = _now.getColorBoundsRect( 0xFFFFFFFF, 0xFFFFFFFF, true );
		_act = ( area.width >( _src._width / 100) * _min || area.height > (_src._height / 100) * _min );

		if ( _act )
		{
			_box = area;
			x = _box.x + (_box.width / 2);
			y = _box.y + (_box.width / 2);
		}
		_act = false;
	}
	
	/*
	========================================================
	| Getters + Setters
	========================================================
	*/
	
	/**
	 * The image the MotionTracker is working from
	 */
	public function get trackingImage():BitmapData { return _now; }
	/**
	 * The area of the image the MotionTracker is working from
	 */
	public function get trackingArea():Rectangle { return new Rectangle( _src._x, _src._y, _src._width, _src._height ); }
	/**
	 * Whether or not movement is currently being detected
	 */
	public function get hasMovement():Boolean { return _act; }
	/**
	 * The area in which movement is being detected
	 */
	public function get motionArea():Rectangle { return _box; }
	
	/* INPUT */
	
	/**
	 * The video (usualy created from a Camera) used to track motion
	 */
	public function get input():MovieClip { return _src; }
	public function set input( v:MovieClip )
	{
		_src = v;
		if ( _now != null ) { _now.dispose(); _old.dispose(); }
		_now = new BitmapData( v._width, v._height, false, 0 );
		_old = new BitmapData( v._width, v._height, false, 0 );
	}
	
	/* BLUR */
	
	/**
	 * the blur being applied to the input in order to improve accuracy
	 */
	public function get blur():Number { return _blr.blurX;trace(_blr.blurY) }
	public function set blur( n:Number ):Void { _blr.blurX = _blr.blurY = n; }
	
	/* BRIGHTNESS */
	
	/**
	 * The brightness filter being applied to the input
	 */
	public function get brightness():Number { return _cmx.brightness; }
	public function set brightness( n:Number ):Void
	{
		_cmx.brightness = n;
		_col = new ColorMatrixFilter( _cmx.getMatrix() );
	}
	
	/* CONTRAST */
	
	/**
	 * The contrast filter being applied to the input
	 */
	public function get contrast():Number { return _cmx.contrast; }
	public function set contrast( n:Number ):Void
	{
		_cmx.contrast = n;
		_col = new ColorMatrixFilter( _cmx.getMatrix() );
	}
	
	/* MIN AREA */
	
	
	/**
	 * The minimum area (percent of the input dimensions) of movement to be considered movement
	 */
	public function get minArea():Number { return _min; }
	public function set minArea( n:Number ):Void
	{
		if ( n < 0 ) return;
		_min = n;
	}
	
	/* FLIP INPUT */
	
	/**
	 * Whether or not to flip the input for mirroring
	 */
	public function get flipInput():Boolean { return _mtx.a < 1; }
	public function set flipInput( b:Boolean )
	{
		_mtx = new Matrix();
		if (b) { _mtx.translate( -_src._width, 0 ); _mtx.scale( -1, 1 ); }
	}
	
}

