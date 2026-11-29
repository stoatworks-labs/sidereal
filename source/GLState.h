#pragma once

#include <FFGLSDK.h>

namespace sidereal
{
/**
    The host's GL state, put back as it was found: the fleet's HostGLState
    (downlink's), widened to the sixteen texture units this plugin's composite
    reaches past.

    v0.1.0 carried a narrower guard (radar's, by way of vectrix and
    resolume-scopes) that saved what the passes CHANGED and assumed the rest
    came back as a default: it left the composite's program bound, the
    unpack alignment at the 1 its tables are uploaded with, and every texture
    unit the composite had used cleared to 0 -- the host's own textures on
    units 0 to 11 gone. InitGL had no guard at all, and building the quad
    through ffglex leaves the vertex array and the array buffer at 0, with
    the light curve's upload clearing the active unit's texture. Resolume
    renders the rest of the composition with whatever a plugin leaves, so the
    fleet's rule (from Arena 7.29) is "hand back what was found", not "hand
    back defaults". `sdtest --glstate` is the check.

    It also sets what the passes depend on while they draw. Every pass but the
    sprites' writes data, not a picture: a host that left blending on would
    blend the field into the last frame's, a scissor would clip a pass,
    culling or a colour mask would drop it, and the tables are uploaded from
    client memory, tightly packed -- a host's pixel-unpack buffer, or a row
    length of its own, would make them read the wrong bytes. FFGL promises a
    host hands over default state; this does not rely on it. Capture in the
    constructor, restore in the destructor, so every early return puts the
    state back.

    Texture units 0 to 15 are kept, which covers the twelve the composite
    binds and an active unit a host might leave anywhere below 16; past that,
    the active unit's binding is kept on its own.
*/
class HostGLState
{
public:
	static constexpr int kUnits = 16;

	HostGLState()
	{
		glGetIntegerv( GL_VIEWPORT, viewport );
		glGetFloatv( GL_COLOR_CLEAR_VALUE, clearColour );
		glGetBooleanv( GL_COLOR_WRITEMASK, colourMask );
		blend            = glIsEnabled( GL_BLEND );
		depthTest        = glIsEnabled( GL_DEPTH_TEST );
		cullFace         = glIsEnabled( GL_CULL_FACE );
		scissorTest      = glIsEnabled( GL_SCISSOR_TEST );
		programPointSize = glIsEnabled( GL_PROGRAM_POINT_SIZE );
		glGetIntegerv( GL_BLEND_SRC_RGB, &blendSrcRGB );
		glGetIntegerv( GL_BLEND_DST_RGB, &blendDstRGB );
		glGetIntegerv( GL_BLEND_SRC_ALPHA, &blendSrcAlpha );
		glGetIntegerv( GL_BLEND_DST_ALPHA, &blendDstAlpha );
		glGetIntegerv( GL_BLEND_EQUATION_RGB, &blendEquationRGB );
		glGetIntegerv( GL_BLEND_EQUATION_ALPHA, &blendEquationAlpha );
		glGetIntegerv( GL_CURRENT_PROGRAM, &program );
		glGetIntegerv( GL_VERTEX_ARRAY_BINDING, &vertexArray );
		glGetIntegerv( GL_ARRAY_BUFFER_BINDING, &arrayBuffer );
		glGetIntegerv( GL_DRAW_FRAMEBUFFER_BINDING, &drawFramebuffer );
		glGetIntegerv( GL_READ_FRAMEBUFFER_BINDING, &readFramebuffer );
		glGetIntegerv( GL_PIXEL_UNPACK_BUFFER_BINDING, &unpackBuffer );
		glGetIntegerv( GL_PACK_ALIGNMENT, &packAlignment );
		glGetIntegerv( GL_UNPACK_ALIGNMENT, &unpackAlignment );
		glGetIntegerv( GL_UNPACK_ROW_LENGTH, &unpackRowLength );
		glGetIntegerv( GL_UNPACK_SKIP_PIXELS, &unpackSkipPixels );
		glGetIntegerv( GL_UNPACK_SKIP_ROWS, &unpackSkipRows );
		glGetIntegerv( GL_ACTIVE_TEXTURE, &activeTexture );
		glGetIntegerv( GL_TEXTURE_BINDING_2D, &activeUnitTexture );
		for( int unit = 0; unit < kUnits; ++unit )
		{
			glActiveTexture( static_cast< GLenum >( GL_TEXTURE0 + unit ) );
			glGetIntegerv( GL_TEXTURE_BINDING_2D, &textures[ unit ] );
		}
		glActiveTexture( static_cast< GLenum >( activeTexture ) );

		//What the passes draw with.
		glDisable( GL_BLEND );
		glBlendEquation( GL_FUNC_ADD );
		glDisable( GL_DEPTH_TEST );
		glDisable( GL_CULL_FACE );
		glDisable( GL_SCISSOR_TEST );
		glColorMask( GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE );
		//The tables are uploaded from client memory; uploadTable sets its own
		//alignment of 1, the rest must be the defaults.
		glBindBuffer( GL_PIXEL_UNPACK_BUFFER, 0 );
		glPixelStorei( GL_UNPACK_ROW_LENGTH, 0 );
		glPixelStorei( GL_UNPACK_SKIP_PIXELS, 0 );
		glPixelStorei( GL_UNPACK_SKIP_ROWS, 0 );
	}

	~HostGLState()
	{
		glViewport( viewport[ 0 ], viewport[ 1 ], viewport[ 2 ], viewport[ 3 ] );
		glClearColor( clearColour[ 0 ], clearColour[ 1 ], clearColour[ 2 ], clearColour[ 3 ] );
		glColorMask( colourMask[ 0 ], colourMask[ 1 ], colourMask[ 2 ], colourMask[ 3 ] );
		enable( GL_BLEND, blend );
		enable( GL_DEPTH_TEST, depthTest );
		enable( GL_CULL_FACE, cullFace );
		enable( GL_SCISSOR_TEST, scissorTest );
		enable( GL_PROGRAM_POINT_SIZE, programPointSize );
		glBlendFuncSeparate( static_cast< GLenum >( blendSrcRGB ), static_cast< GLenum >( blendDstRGB ),
		                     static_cast< GLenum >( blendSrcAlpha ), static_cast< GLenum >( blendDstAlpha ) );
		glBlendEquationSeparate( static_cast< GLenum >( blendEquationRGB ), static_cast< GLenum >( blendEquationAlpha ) );
		glUseProgram( static_cast< GLuint >( program ) );
		glBindVertexArray( static_cast< GLuint >( vertexArray ) );
		glBindBuffer( GL_ARRAY_BUFFER, static_cast< GLuint >( arrayBuffer ) );
		glBindFramebuffer( GL_DRAW_FRAMEBUFFER, static_cast< GLuint >( drawFramebuffer ) );
		glBindFramebuffer( GL_READ_FRAMEBUFFER, static_cast< GLuint >( readFramebuffer ) );
		glBindBuffer( GL_PIXEL_UNPACK_BUFFER, static_cast< GLuint >( unpackBuffer ) );
		glPixelStorei( GL_PACK_ALIGNMENT, packAlignment );
		glPixelStorei( GL_UNPACK_ALIGNMENT, unpackAlignment );
		glPixelStorei( GL_UNPACK_ROW_LENGTH, unpackRowLength );
		glPixelStorei( GL_UNPACK_SKIP_PIXELS, unpackSkipPixels );
		glPixelStorei( GL_UNPACK_SKIP_ROWS, unpackSkipRows );
		for( int unit = 0; unit < kUnits; ++unit )
		{
			glActiveTexture( static_cast< GLenum >( GL_TEXTURE0 + unit ) );
			glBindTexture( GL_TEXTURE_2D, static_cast< GLuint >( textures[ unit ] ) );
		}
		glActiveTexture( static_cast< GLenum >( activeTexture ) );
		if( activeTexture - static_cast< GLint >( GL_TEXTURE0 ) >= kUnits )
			glBindTexture( GL_TEXTURE_2D, static_cast< GLuint >( activeUnitTexture ) );
	}

	/// The host's viewport, as it was on the way in.
	const GLint* Viewport() const
	{
		return viewport;
	}

	HostGLState( const HostGLState& )            = delete;
	HostGLState& operator=( const HostGLState& ) = delete;

private:
	static void enable( GLenum cap, GLboolean on )
	{
		if( on )
			glEnable( cap );
		else
			glDisable( cap );
	}

	GLint viewport[ 4 ]       = {};
	GLfloat clearColour[ 4 ]  = {};
	GLboolean colourMask[ 4 ] = { GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE };
	GLboolean blend = GL_FALSE, depthTest = GL_FALSE, cullFace = GL_FALSE, scissorTest = GL_FALSE, programPointSize = GL_FALSE;
	GLint blendSrcRGB = 0, blendDstRGB = 0, blendSrcAlpha = 0, blendDstAlpha = 0;
	GLint blendEquationRGB = 0, blendEquationAlpha = 0;
	GLint program = 0, vertexArray = 0, arrayBuffer = 0;
	GLint drawFramebuffer = 0, readFramebuffer = 0;
	GLint unpackBuffer = 0, packAlignment = 4, unpackAlignment = 4;
	GLint unpackRowLength = 0, unpackSkipPixels = 0, unpackSkipRows = 0;
	GLint activeTexture = GL_TEXTURE0, activeUnitTexture = 0;
	GLint textures[ kUnits ] = {};
};

/// Unbind texture units 1 .. count-1 by hand, leaving unit 0 active.
///
/// Call it after the draw, inside the scope of a pass that binds THREE or
/// more units. Every `ffglex::Scoped2DTextureBinding` clears to 0 on exit on
/// whichever unit is active THEN, and every `ScopedSamplerActivation` sets
/// unit 0 on exit -- so unwinding three interleaved pairs clears unit 2, sets
/// unit 0, and then "clears unit 1" on unit 0. Unit 1 stays bound into the
/// host's context, and after DeInitGL it is a deleted texture. Two pairs
/// happen to unwind correctly, which is why the pattern looked safe.
inline void releaseTextureUnits( int count )
{
	for( int unit = count - 1; unit >= 1; --unit )
	{
		glActiveTexture( static_cast< GLenum >( GL_TEXTURE0 + unit ) );
		glBindTexture( GL_TEXTURE_2D, 0 );
	}
	glActiveTexture( GL_TEXTURE0 );
}

/// Unbind texture units 0 .. count-1 and leave unit 0 active. For a pass
/// that binds its units by hand -- the march and the composite bind up to
/// eight, far past what the scoped bindings can unwind (see above).
inline void unbindTextureUnits( int count )
{
	for( int unit = count - 1; unit >= 0; --unit )
	{
		glActiveTexture( static_cast< GLenum >( GL_TEXTURE0 + unit ) );
		glBindTexture( GL_TEXTURE_2D, 0 );
	}
}

/// Bind `texture` to `unit` by hand.
inline void bindUnit( int unit, GLuint texture )
{
	glActiveTexture( static_cast< GLenum >( GL_TEXTURE0 + unit ) );
	glBindTexture( GL_TEXTURE_2D, texture );
}

/// Additive. The sheet's segments are splatted with this: emission adds.
inline void setAdditiveBlend()
{
	glEnable( GL_BLEND );
	glBlendFunc( GL_ONE, GL_ONE );
}

/// Premultiplied "over", for putting a finished image onto the output.
inline void setOverBlend()
{
	glEnable( GL_BLEND );
	glBlendFunc( GL_ONE, GL_ONE_MINUS_SRC_ALPHA );
}

} // namespace sidereal
