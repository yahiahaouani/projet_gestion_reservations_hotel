package com.hotel.filters;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebFilter("/*")
public class AuthFilter implements Filter {
    
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);
        
        String loginURI = req.getContextPath() + "/auth/login.jsp";
        String registerURI = req.getContextPath() + "/auth/register.jsp";
        String authURI = req.getContextPath() + "/auth";
        String resourcesURI = req.getContextPath() + "/assets/";
        
        boolean loggedIn = session != null && session.getAttribute("user") != null;
        boolean loginRequest = req.getRequestURI().equals(loginURI) 
                            || req.getRequestURI().equals(registerURI)
                            || req.getRequestURI().equals(authURI);
        boolean resourceRequest = req.getRequestURI().startsWith(resourcesURI);
        
        if (loggedIn || loginRequest || resourceRequest || req.getRequestURI().endsWith(".css") 
            || req.getRequestURI().endsWith(".js") || req.getRequestURI().endsWith(".png")
            || req.getRequestURI().endsWith(".jpg") || req.getRequestURI().endsWith("index.jsp")) {
            chain.doFilter(request, response);
        } else {
            res.sendRedirect(req.getContextPath() + "/auth/login.jsp");
        }
    }
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}
    
    @Override
    public void destroy() {}
}